// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <algorithm>
#include <vector>
#include <numeric>

void partitions(std::vector<size_t> args) {
  std::cout << "\npartitions([";
  for (size_t i = 0; i < args.size(); ++i) {
    std::cout << (i ? ", " : "") << args[i];
  }
  std::cout << "]) -> \n\n";
  size_t sum = std::accumulate(std::begin(args), std::end(args), 0);
  std::vector<size_t> nums(sum);
  std::iota(std::begin(nums), std::end(nums), 1);
  do {
    size_t total_index = 0;
    std::vector<std::vector<size_t>> parts;
    for (const auto& a : args) {
      std::vector<size_t> part;
      bool cont = true;
      for (size_t j = 0; j < a; ++j) {
        for (const auto& p : part) {
          if (nums[total_index] < p) {
            cont = false;
            break;
          }
        }
        if (cont) {
          part.push_back(nums[total_index]);
          ++total_index;
        }
      }
      if (part.size() != a) {
        break;
      }
      parts.push_back(part);
    }
    if (parts.size() == args.size()) {
      std::cout << "    [";
      for (size_t i = 0; i < parts.size(); ++i) {
        std::cout << (i ? ", [" : "[");
        for (size_t j = 0; j < parts[i].size(); ++j) {
          std::cout << (j ? ", " : "") << parts[i][j];
        }
        std::cout << "]";
      }
      std::cout << "]\n";
    }
  } while (std::next_permutation(std::begin(nums), std::end(nums)));
}

int main() {
  std::cout << "Tests of the partitions function:\n";
  partitions({ 2, 0, 2 });
  partitions({ 1, 1, 1 });
  return 0;
}
