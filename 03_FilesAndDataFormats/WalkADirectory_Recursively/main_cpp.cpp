// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
#include <algorithm>
#include <filesystem>
#include <iostream>
#include <string>
#include <vector>

namespace fs = std::filesystem;

int main() {
  fs::path current_dir("rsc/music");
  std::vector<std::string> found;
  // list all files containing an mp3 extension
  for (auto &file : fs::recursive_directory_iterator(current_dir)) {
    if (file.path().extension() == ".mp3")
      found.push_back(file.path().lexically_relative(current_dir).generic_string());
  }
  std::sort(found.begin(), found.end());
  for (auto &name : found)
    std::cout << name << std::endl;
}
