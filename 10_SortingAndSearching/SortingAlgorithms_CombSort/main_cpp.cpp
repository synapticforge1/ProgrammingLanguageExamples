// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>

#include <iterator>
template<class ForwardIterator>
void combsort ( ForwardIterator first, ForwardIterator last )
{
    static const double shrink_factor = 1.247330950103979;
    typedef typename std::iterator_traits<ForwardIterator>::difference_type difference_type;
    difference_type gap = std::distance(first, last);
    bool swaps = true;

    while ( (gap > 1) || (swaps == true) ){
        if (gap > 1)
            gap = static_cast<difference_type>(gap/shrink_factor);

        swaps = false;
        ForwardIterator itLeft(first);
        ForwardIterator itRight(first); std::advance(itRight, gap);

        for ( ; itRight!=last; ++itLeft, ++itRight ){
            if ( (*itRight) < (*itLeft) ){
                std::iter_swap(itLeft, itRight);
                swaps = true;
            }
        }
    }
}

void sort_array(std::vector<int>& a) {
    combsort(a.begin(), a.end());
}

static void show(const std::vector<int>& a) {
    for (size_t i = 0; i < a.size(); i++)
        std::cout << a[i] << (i + 1 == a.size() ? "\n" : " ");
}

int main() {
    std::vector<int> a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
    show(a);
    sort_array(a);
    show(a);
}
