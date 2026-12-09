// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>

// This only works for random access iterators
template <typename iterator>
void cocktail_shaker_sort(iterator begin, iterator end) {
    if (begin == end)
        return;
    for (--end; begin < end; ) {
        iterator new_begin = end;
        iterator new_end = begin;
        for (iterator i = begin; i < end; ++i) {
            iterator j = i + 1;
            if (*j < *i) {
                std::iter_swap(i, j);
                new_end = i;
            }
        }
        end = new_end;
        for (iterator i = end; i > begin; --i) {
            iterator j = i - 1;
            if (*i < *j) {
                std::iter_swap(i, j);
                new_begin = i;
            }
        }
        begin = new_begin;
    }
}

void sort_array(std::vector<int>& v) {
    cocktail_shaker_sort(v.begin(), v.end());
}

static void show(const std::vector<int>& a) {
    for (size_t i = 0; i < a.size(); i++)
        std::cout << a[i] << (i + 1 == a.size() ? "\n" : " ");
}

int main() {
    std::vector<int> a = {7, 6, 5, 9, 8, 4, 3, 1, 2, 0};
    show(a);
    sort_array(a);
    show(a);
}
