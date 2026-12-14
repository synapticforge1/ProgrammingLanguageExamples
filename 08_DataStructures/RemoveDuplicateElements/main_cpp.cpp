// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <set>
#include <string>
#include <variant>
#include <vector>

// An element is either an integer or a string (the shared data mixes both).
using Item = std::variant<int, std::string>;

int main() {
  std::vector<Item> data = {1, 2, 3, std::string("a"), std::string("b"), std::string("c"),
                            2, 3, 4, std::string("b"), std::string("c"), std::string("d")};

  // Keep the first occurrence of each element, in order: a set remembers what was seen.
  std::set<Item> seen;
  data.erase(std::remove_if(data.begin(), data.end(),
                            [&seen](const Item& x) { return !seen.insert(x).second; }),
             data.end());

  std::cout << "[";
  for (size_t i = 0; i < data.size(); i++) {
    if (i > 0) std::cout << ", ";
    if (std::holds_alternative<int>(data[i]))
      std::cout << std::get<int>(data[i]);
    else
      std::cout << "'" << std::get<std::string>(data[i]) << "'";
  }
  std::cout << "]" << std::endl;
  return 0;
}
