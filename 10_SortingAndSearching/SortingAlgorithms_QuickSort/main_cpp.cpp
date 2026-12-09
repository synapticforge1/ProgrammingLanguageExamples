// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for C++23 (std::bind2nd was removed, replaced by lambdas). See ATTRIBUTION.md.
#include <iostream>
#include <iterator>
#include <algorithm> // for std::partition
#include <functional> // for std::less

template<typename RandomAccessIterator,
         typename Order>
 void quicksort(RandomAccessIterator first, RandomAccessIterator last, Order order)
{
  if (last - first > 1)
  {
    RandomAccessIterator split = std::partition(first+1, last, [&](const auto& x) { return order(x, *first); });
    std::iter_swap(first, split-1);
    quicksort(first, split-1, order);
    quicksort(split, last, order);
  }
}

template<typename RandomAccessIterator>
 void quicksort(RandomAccessIterator first, RandomAccessIterator last)
{
  quicksort(first, last, std::less<typename std::iterator_traits<RandomAccessIterator>::value_type>());
}

template <typename It>
void print(It begin, It end) {
  for (auto i = begin; i != end; ++i) std::cout << (i == begin ? "" : " ") << *i;
  std::cout << "\n";
}

int main() {
  int a[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  print(std::begin(a), std::end(a));
  quicksort(std::begin(a), std::end(a));
  print(std::begin(a), std::end(a));
}
