// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <vector>

static void show(int idx, const std::vector<int>& v) {
  std::cout << "list" << idx << " : [";
  for (size_t i = 0; i < v.size(); i++) std::cout << (i ? ", " : "") << v[i];
  std::cout << "]" << std::endl;
}

int main() {
  std::vector<int> a1 = {1, 2, 3, 4, 5};
  std::vector<int> a2 = {1, 2, 1, 5, 2, 2};
  std::vector<int> a3 = {1, 2, 1, 5, 2};
  std::vector<int> a4 = {1, 2, 1, 5, 2};
  std::vector<int> a5 = {1, 2, 1, 3, 2};
  std::vector<int> a6 = {1, 2, 0, 4, 4, 0, 0, 0};
  std::vector<int> a7 = {1, 2, 0, 4, 4, 1, 0, 0};
  std::vector<std::vector<int>> lists = {a1, a2, a3, a4, a5, a6, a7};

  for (size_t i = 0; i < lists.size(); i++) show((int)i + 1, lists[i]);
  std::cout << std::endl;

  // std::vector's operator< is the lexicographic order from the RC solution;
  // "x > y" is evaluated as "y < x".
  std::cout << std::boolalpha;
  for (size_t i = 0; i + 1 < lists.size(); i++) {
    std::string r = (lists[i + 1] < lists[i]) ? "True" : "False";
    std::cout << "list" << i + 1 << " > list" << i + 2 << " = " << r << std::endl;
  }
  return 0;
}
