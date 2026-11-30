#include "SavedFacts.hpp"
#include <RED4ext/RED4ext.hpp>
#include <ShlObj.h>
#include <windows.h>
#include <memory>

namespace {
int classifySlot(std::string_view slot) {
    if (!recap::validSlot(slot)) return -1;
    PWSTR raw = nullptr;
    if (FAILED(SHGetKnownFolderPath(FOLDERID_SavedGames, KF_FLAG_DONT_VERIFY, nullptr, &raw))) return -1;
    std::unique_ptr<wchar_t, decltype(&CoTaskMemFree)> known(raw, &CoTaskMemFree);
    std::filesystem::path path(known.get());
    for (auto component : {std::string("CD Projekt Red"), std::string("Cyberpunk 2077"), std::string(slot), std::string("sav.dat")}) {
        path /= component;
        DWORD attrs = GetFileAttributesW(path.c_str());
        if (attrs == INVALID_FILE_ATTRIBUTES || (attrs & FILE_ATTRIBUTE_REPARSE_POINT)) return -1;
    }
    return recap::postTower(path) ? 1 : 0;
}

void classify(RED4ext::IScriptable*, RED4ext::CStackFrame* frame, int32_t* out, int64_t) {
    RED4ext::CString slot;
    RED4ext::GetParameter(frame, &slot);
    ++frame->code;
    if (!out) return;
    *out = -1;
    try { *out = classifySlot(slot.c_str()); }
    catch (const std::exception&) { /* Missing, mid-sync or unknown format uses the native recap. */ }
}
void registerReader() {
    auto owner = RED4ext::CRTTISystem::Get()->GetClass("gameuiSaveHandlingController");
    if (!owner) return;
    RED4ext::CBaseFunction::Flags flags{.isNative = true, .isStatic = true};
    auto fn = RED4ext::CClassStaticFunction::Create(owner, "PTFRClassifyRecapSlot", "PTFRClassifyRecapSlot", &classify, flags);
    fn->AddParam("String", "slot");
    fn->SetReturnType("Int32");
    owner->RegisterFunction(fn);
}
}

RED4EXT_C_EXPORT bool RED4EXT_CALL Main(RED4ext::v1::PluginHandle, RED4ext::v1::EMainReason reason, const RED4ext::v1::Sdk*) {
    if (reason == RED4ext::v1::EMainReason::Load)
        RED4ext::CRTTISystem::Get()->AddPostRegisterCallback(registerReader);
    return true;
}
RED4EXT_C_EXPORT void RED4EXT_CALL Query(RED4ext::v1::PluginInfo* info) {
    info->name = L"PTFR Startup Recap";
    info->author = L"Post Tower Continuation and Free Roam";
    info->version = RED4EXT_V1_SEMVER(0, 1, 0);
    info->runtime = RED4EXT_V1_RUNTIME_VERSION_2_50;
    info->sdk = RED4EXT_V1_SDK_VERSION_CURRENT;
}
RED4EXT_C_EXPORT uint32_t RED4EXT_CALL Supports() { return RED4EXT_API_VERSION_1; }
