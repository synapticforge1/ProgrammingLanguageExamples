// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

int main()
{
    const char *array[] = { "foo", "bar", "baz", "biff" };

    // Acquire the length of the array by dividing the size of all elements by the size of the first element.
    int length = sizeof(array) / sizeof(array[0]);

    printf("the array has %d elements\n", length);

    return 0;
}
