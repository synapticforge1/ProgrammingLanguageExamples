// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdlib.h>  /* qsort() */
#include <stdio.h>   /* printf() */

int intcmp(const void *aa, const void *bb)
{
    const int *a = aa, *b = bb;
    return (*a < *b) ? -1 : (*a > *b);
}

static void show(const int *nums, int n)
{
    for (int i = 0; i < n; i++)
        printf("%d%s", nums[i], i == n - 1 ? "\n" : " ");
}

int main()
{
    int nums[5] = {2,4,3,1,2};
    show(nums, 5);
    qsort(nums, 5, sizeof(int), intcmp);
    show(nums, 5);
    return 0;
}
