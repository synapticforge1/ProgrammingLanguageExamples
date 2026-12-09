// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <string>

struct entry {
  std::string name;
  std::string value;
};

int main() {
  entry array[] = { { "David", "Manager" }, { "Alice", "Sales" },
                    { "Joanna", "Director" }, { "Henry", "Admin" },
                    { "Tim", "Sales" }, { "Juan", "Admin" } };

  std::sort(std::begin(array), std::end(array), 
            [](const entry & a, const entry & b) {
    return a.name < b.name;
  });

  for (const auto &e : array) {
    std::cout << e.name << std::string(6 - e.name.size(), ' ') << " : " << e.value << "\n";
  }
}
