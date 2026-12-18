// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to walk rsc and print sorted names. See ATTRIBUTION.md.
#include <algorithm>
#include <filesystem>
#include <iostream>
#include <string>
#include <vector>

namespace fs = std::filesystem;

int main() {
  fs::path current_dir("rsc");
  // list all files containing an mp3 extension
  std::vector<std::string> names;
  for (auto &file : fs::directory_iterator(current_dir)) {
    if (file.path().extension() == ".mp3")
      names.push_back(file.path().filename().string());
  }
  std::sort(names.begin(), names.end());
  for (auto &n : names)
    std::cout << n << std::endl;
}
