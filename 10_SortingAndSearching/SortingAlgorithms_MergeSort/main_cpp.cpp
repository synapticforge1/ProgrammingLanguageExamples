// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <iterator>
#include <algorithm> // for std::inplace_merge
#include <functional> // for std::less

template<typename RandomAccessIterator, typename Order>
 void mergesort(RandomAccessIterator first, RandomAccessIterator last, Order order)
{
  if (last - first > 1)
  {
    RandomAccessIterator middle = first + (last - first) / 2;
    mergesort(first, middle, order);
    mergesort(middle, last, order);
    std::inplace_merge(first, middle, last, order);
  }
}

template<typename RandomAccessIterator>
 void mergesort(RandomAccessIterator first, RandomAccessIterator last)
{
  mergesort(first, last, std::less<typename std::iterator_traits<RandomAccessIterator>::value_type>());
}

template<typename It>
void show(It first, It last)
{
  for (It i = first; i != last; ++i)
    std::cout << (i == first ? "" : " ") << *i;
  std::cout << "\n";
}

int main()
{
  int a[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  show(std::begin(a), std::end(a));
  mergesort(std::begin(a), std::end(a));
  show(std::begin(a), std::end(a));
}
