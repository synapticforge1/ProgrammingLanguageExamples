// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <cstdio>
#include <iterator>

template<typename ForwardIterator>
 void permutation_sort(ForwardIterator begin, ForwardIterator end)
{
  while (std::next_permutation(begin, end))
  {
    // -- this block intentionally left empty --
  }
}

static void show(const int *a, int n)
{
  for (int i = 0; i < n; i++)
    std::printf("%d%s", a[i], i == n - 1 ? "\n" : " ");
}

int main()
{
  int a[] = {4, 65, 2, -31, 0, 99, 2, 83};
  int n = static_cast<int>(std::size(a));
  show(a, n);
  permutation_sort(a, a + n);
  show(a, n);
  return 0;
}
