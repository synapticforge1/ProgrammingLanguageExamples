// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <iterator>

template <typename RandomAccessIterator>
void bubble_sort(RandomAccessIterator begin, RandomAccessIterator end) {
  bool swapped = true;
  while (begin != end-- && swapped) {
    swapped = false;
    for (auto i = begin; i != end; ++i) {
      if (*(i + 1) < *i) {
        std::iter_swap(i, i + 1);
        swapped = true;
      }
    }
  }
}

template <typename It>
void print(It begin, It end) {
  for (auto i = begin; i != end; ++i) std::cout << (i == begin ? "" : " ") << *i;
  std::cout << "\n";
}

int main() {
  int a[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  print(std::begin(a), std::end(a));
  bubble_sort(std::begin(a), std::end(a));
  print(std::begin(a), std::end(a));
}
