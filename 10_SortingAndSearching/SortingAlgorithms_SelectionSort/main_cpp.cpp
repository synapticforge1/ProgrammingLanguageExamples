// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iterator>
#include <iostream>

template<typename ForwardIterator> void selection_sort(ForwardIterator begin,
                                                       ForwardIterator end) {
  for(auto i = begin; i != end; ++i) {
    std::iter_swap(i, std::min_element(i, end));
  }
}

int main() {
  int a[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  for (auto i = std::begin(a); i != std::end(a); ++i)
    std::cout << (i == std::begin(a) ? "" : " ") << *i;
  std::cout << "\n";
  selection_sort(std::begin(a), std::end(a));
  for (auto i = std::begin(a); i != std::end(a); ++i)
    std::cout << (i == std::begin(a) ? "" : " ") << *i;
  std::cout << "\n";
}
