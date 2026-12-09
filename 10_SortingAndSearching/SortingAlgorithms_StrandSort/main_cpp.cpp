// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <list>

template <typename T>
std::list<T> strandSort(std::list<T> lst) {
  if (lst.size() <= 1)
    return lst;
  std::list<T> result;
  std::list<T> sorted;
  while (!lst.empty()) {
    sorted.push_back(lst.front());
    lst.pop_front();
    for (typename std::list<T>::iterator it = lst.begin(); it != lst.end(); ) {
      if (sorted.back() <= *it) {
        sorted.push_back(*it);
        it = lst.erase(it);
      } else
        it++;
    }
    result.merge(sorted);
  }
  return result;
}

template <typename T>
void print(const std::list<T>& l) {
  bool first = true;
  for (const T& x : l) {
    std::cout << (first ? "" : " ") << x;
    first = false;
  }
  std::cout << "\n";
}

int main() {
  std::list<int> a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  print(a);
  print(strandSort(a));
}
