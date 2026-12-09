// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iterator>
#include <iostream>

template<typename RandomAccessIterator>
void gnome_sort(RandomAccessIterator begin, RandomAccessIterator end) {
  auto i = begin + 1;
  auto j = begin + 2;

  while (i < end) {
    if (!(*i < *(i - 1))) {
      i = j;
      ++j;
    } else {
      std::iter_swap(i - 1, i);
      --i;
      if (i == begin) {
        i = j;
        ++j;
      }
    }
  }
}

template<typename It>
void show(It first, It last) {
  for (It p = first; p != last; ++p)
    std::cout << (p == first ? "" : " ") << *p;
  std::cout << "\n";
}

int main() {
  int a[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  show(std::begin(a), std::end(a));
  gnome_sort(std::begin(a), std::end(a));
  show(std::begin(a), std::end(a));
}
