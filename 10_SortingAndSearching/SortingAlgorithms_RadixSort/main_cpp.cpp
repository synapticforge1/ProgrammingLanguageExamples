// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <iterator>

// Radix sort comparator for 32-bit two's complement integers
class radix_test
{
    const int bit; // bit position [0..31] to examine
public:
    radix_test(int offset) : bit(offset) {} // constructor

    bool operator()(int value) const // function call operator
    {
        if (bit == 31) // sign bit
            return value < 0; // negative int to left partition
        else
            return !(value & (1 << bit)); // 0 bit to left partition
    }
};

// Least significant digit radix sort
void lsd_radix_sort(int *first, int *last)
{
    for (int lsb = 0; lsb < 32; ++lsb) // least-significant-bit
    {
        std::stable_partition(first, last, radix_test(lsb));
    }
}

// Most significant digit radix sort (recursive)
void msd_radix_sort(int *first, int *last, int msb = 31)
{
    if (first != last && msb >= 0)
    {
        int *mid = std::partition(first, last, radix_test(msb));
        msb--; // decrement most-significant-bit
        msd_radix_sort(first, mid, msb); // sort left partition
        msd_radix_sort(mid, last, msb); // sort right partition
    }
}

static void print(const int *first, const int *last)
{
    for (const int *p = first; p != last; ++p)
        std::cout << (p == first ? "" : " ") << *p;
    std::cout << "\n";
}

// test radix_sort
int main()
{
    int data[] = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    const int n = 10;

    print(data, data + n);
    lsd_radix_sort(data, data + n);
    // msd_radix_sort(data, data + n);
    print(data, data + n);

    return 0;
}
