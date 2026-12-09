// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>

int circlesort(int* arr, int lo, int hi, int swaps) {
    if(lo == hi) {
        return swaps;
    }
    int high = hi;
    int low = lo;
    int mid = (high - low) / 2;
    while(lo < hi) {
        if(arr[lo] > arr[hi]) {
            int temp = arr[lo];
            arr[lo] = arr[hi];
            arr[hi] = temp;
            swaps++;
        }
        lo++;
        hi--;
    }

    if(lo == hi) {
        if(arr[lo] > arr[hi+1]) {
            int temp = arr[lo];
            arr[lo] = arr[hi+1];
            arr[hi+1] = temp;
            swaps++;
        }
    }
    swaps = circlesort(arr, low, low+mid, swaps);
    swaps = circlesort(arr, low+mid+1, high, swaps);
    return swaps;
}

void sort_array(std::vector<int>& a) {
    while(circlesort(a.data(), 0, (int)a.size() - 1, 0)) {}
}

static void show(const std::vector<int>& a) {
    for (size_t i = 0; i < a.size(); i++)
        std::cout << a[i] << (i + 1 == a.size() ? "\n" : " ");
}

int main() {
    std::vector<int> a = {5, -1, 101, -4, 0, 1, 8, 6, 2, 3};
    show(a);
    sort_array(a);
    show(a);
}
