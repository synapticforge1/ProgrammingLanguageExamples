// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for std::filesystem instead of Boost. See ATTRIBUTION.md.
#include <filesystem>
#include <iostream>
#include <set>
#include <string>

namespace fs = std::filesystem;

int main(void)
{
    std::set<std::string> tree;

    for (auto it = fs::directory_iterator(fs::current_path()); it != fs::directory_iterator(); ++it)
        tree.insert(it->path().filename().string());

    for (const auto& entry : tree)
        std::cout << entry << '\n';
}
