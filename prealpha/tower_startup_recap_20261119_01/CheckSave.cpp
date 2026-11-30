#include "SavedFacts.hpp"
#include <iostream>
int wmain(int argc, wchar_t** argv) {
    if (argc != 2) return 3;
    try {
        std::cout << (recap::postTower(argv[1]) ? "post-Tower\n" : "vanilla\n");
        return 0;
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 2;
    }
}
