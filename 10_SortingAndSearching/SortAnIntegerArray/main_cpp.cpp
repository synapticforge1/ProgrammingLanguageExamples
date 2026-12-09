// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>

int main()
{
    int nums[] = {2,4,3,1,2};
    const int n = sizeof(nums)/sizeof(int);
    for (int i = 0; i < n; i++) std::cout << nums[i] << (i == n - 1 ? "\n" : " ");
    std::sort(nums, nums+sizeof(nums)/sizeof(int));
    for (int i = 0; i < n; i++) std::cout << nums[i] << (i == n - 1 ? "\n" : " ");
    return 0;
}
