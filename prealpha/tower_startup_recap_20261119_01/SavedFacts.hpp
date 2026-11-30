#pragma once

#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <limits>
#include <span>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>
#include "lz4.h"

namespace recap {
using Bytes = std::vector<uint8_t>;
using View = std::span<const uint8_t>;

inline void require(bool ok) {
    if (!ok) throw std::runtime_error("Unsupported save data");
}

class Cursor {
    View rest;
public:
    explicit Cursor(View bytes) : rest(bytes) {}
    View take(size_t n) {
        require(n <= rest.size());
        auto result = rest.first(n);
        rest = rest.subspan(n);
        return result;
    }
    bool empty() const { return rest.empty(); }
    uint8_t byte() { return take(1)[0]; }
    uint32_t word() {
        uint32_t n;
        std::memcpy(&n, take(4).data(), 4);
        return n;
    }
    int vlq() {
        uint8_t b = byte();
        bool negative = (b & 128) != 0;
        uint64_t value = b & 63;
        bool more = (b & 64) != 0;
        for (int shift = 6; more; shift += 7) {
            require(shift <= 27);
            b = byte();
            value |= uint64_t(b & 127) << shift;
            more = (b & 128) != 0;
        }
        require(value <= INT32_MAX);
        return negative ? -int(value) : int(value);
    }
    std::string_view name() {
        auto len = vlq();
        require(len >= -512 && len <= 512);
        auto raw = take(len <= 0 ? -len : len * 2);
        // The engine's indexed node type names are ASCII. Skip UTF-16 names.
        if (len > 0) return {};
        return {reinterpret_cast<const char*>(raw.data()), raw.size()};
    }
};

inline bool tag(View bytes, std::string_view value) {
    return bytes.size() >= value.size() && std::memcmp(bytes.data(), value.data(), value.size()) == 0;
}

class SaveFile {
    std::ifstream stream;
public:
    uint64_t size;
    explicit SaveFile(const std::filesystem::path& path) : stream(path, std::ios::binary | std::ios::ate) {
        require(stream.good());
        size = static_cast<uint64_t>(stream.tellg());
        require(size >= 64 && size <= INT32_MAX);
    }
    Bytes read(uint64_t pos, size_t length) {
        require(pos <= size && length <= size - pos);
        Bytes result(length);
        stream.seekg(pos);
        stream.read(reinterpret_cast<char*>(result.data()), length);
        require(stream.good());
        return result;
    }
};

struct Table { uint32_t id, offset, size; };
struct Directory {
    uint32_t offset{}, length{}, id{}, child{};
    std::vector<Table> tables;
};

inline Directory findFacts(View footer) {
    Cursor r(footer);
    require(tag(r.take(4), "EDON"));
    auto entries = r.vlq();
    require(entries > 0 && entries <= 200000);
    Directory db;
    for (int i = 0; i < entries; ++i) {
        auto type = r.name();
        r.word(); // next sibling
        auto child = r.word(), offset = r.word(), size = r.word();
        if (type == "FactsDB") {
            require(!db.length && size >= 5 && size <= 32 * 1024 * 1024);
            db.offset = offset; db.length = size; db.id = i; db.child = child;
        } else if (type == "FactsTable") {
            require(db.tables.size() < 255 && size >= 5);
            db.tables.push_back({static_cast<uint32_t>(i), offset, size});
        }
    }
    require(r.empty() && db.length && !db.tables.empty() && db.child == db.tables.front().id);
    return db;
}

// Node offsets address the decompressed stream, whose prefix extends to the first chunk.
inline Bytes readFacts(SaveFile& file, uint32_t footer, const Directory& db) {
    const auto prefix = file.read(0, static_cast<size_t>(std::min<uint64_t>(file.size, 1024)));
    require(tag(prefix, "VASC"));
    constexpr std::string_view magic = "FZLC";
    const auto at = std::search(prefix.begin()+4, prefix.end(), magic.begin(), magic.end());
    require(at != prefix.end());
    const auto offset = size_t(at - prefix.begin()) + 4;
    Cursor h(View(prefix).subspan(offset));
    auto count = h.word();
    require(count && count <= 16384);
    const auto indexBytes = file.read(offset+4, size_t(count)*12);
    Cursor index(indexBytes);
    Bytes result;
    result.reserve(db.length);
    uint64_t logical = 0, physical = 0;
    const uint64_t end = uint64_t(db.offset) + db.length;
    for (uint32_t i=0; i<count; ++i) {
        const auto pos = index.word(), stored = index.word(), raw = index.word();
        if (!i) {
            require(pos >= offset+4+indexBytes.size());
            physical = logical = pos;
        }
        require(pos == physical && uint64_t(pos)+stored <= footer && raw <= 4*1024*1024 && stored <= 5*1024*1024);
        const auto left = std::max<uint64_t>(logical, db.offset);
        const auto right = std::min<uint64_t>(logical + raw, end);
        if (left < right) {
            auto block = file.read(pos, stored);
            if (tag(block, "4ZLX")) {
                Cursor b(block);
                b.take(4);
                require(b.word() == raw);
                auto data = b.take(stored-8);
                Bytes inflated(raw);
                require(LZ4_decompress_safe(reinterpret_cast<const char*>(data.data()),
                    reinterpret_cast<char*>(inflated.data()), int(data.size()), int(raw)) == int(raw));
                block = std::move(inflated);
            } else require(stored == raw);
            result.insert(result.end(), block.begin() + (left-logical), block.begin() + (right-logical));
        }
        logical += raw; physical += stored;
    }
    require(physical == footer && result.size() == db.length);
    return result;
}

constexpr uint32_t factHash(std::string_view text) {
    uint32_t h=2166136261u;
    for (unsigned char c : text) h=(h^c)*16777619u;
    return h;
}

inline bool postTower(const std::filesystem::path& path) {
    SaveFile file(path);
    const auto end = file.read(file.size-8, 8);
    Cursor tail(end);
    const auto index = tail.word();
    require(tag(tail.take(4), "ENOD") && index < file.size-8 && file.size-8-index <= 16*1024*1024);
    auto db = findFacts(file.read(index, static_cast<size_t>(file.size-8-index)));
    auto bytes = readFacts(file, index, db);
    Cursor header(bytes);
    require(header.word() == db.id && header.byte() == db.tables.size());
    // These are the active free-roam receipt and genuine ending completion.
    constexpr std::array keys{factHash("PostTowerFreeRoamActive"), factHash("q307_done")};
    std::array<bool, keys.size()> seen{};
    bool blocked = false;
    size_t next = 5;
    for (const auto& entry : db.tables) {
        require(uint64_t(db.offset)+next == entry.offset && next <= bytes.size() && entry.size <= bytes.size()-next);
        Cursor table(View(bytes).subspan(next, entry.size));
        require(table.word() == entry.id);
        const auto count = table.vlq();
        require(count >= 0 && uint64_t(count)*8 <= entry.size);
        Cursor names(table.take(size_t(count)*4));
        for (int i=0; i<count; ++i) {
            const auto name = names.word(), value = table.word();
            for (size_t j=0; j<keys.size(); ++j) {
                if (name == keys[j]) { seen[j] = true; blocked |= value != 1; }
            }
            if (name == factHash("q307_active") && value != 0) blocked = true;
        }
        require(table.empty());
        next += entry.size;
    }
    require(next == bytes.size());
    return !blocked && std::all_of(seen.begin(), seen.end(), [](bool yes){ return yes; });
}

inline bool validSlot(std::string_view name) {
    return !name.empty() && name.size() <= 128 && std::all_of(name.begin(), name.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c=='-' || c=='_';
    });
}
} // namespace recap
