// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <vector>
#include <iostream>

static void show(const std::vector<int>& v) {
  std::cout << "[";
  for (std::size_t i = 0; i < v.size(); ++i) std::cout << (i ? ", " : "") << v[i];
  std::cout << "]";
}

int main() {
  std::vector<int> a {1, 2, 3, 4, 5};
  std::vector<int> b(5, 6);
  std::vector<int> c = a;

  c.insert(c.end(), b.begin(), b.end());

  show(a);
  std::cout << " ~ ";
  show(b);
  std::cout << " => ";
  show(c);
  std::cout << std::endl;
  return 0;
}
