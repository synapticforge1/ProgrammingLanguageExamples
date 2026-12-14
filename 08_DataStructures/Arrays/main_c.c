// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Transliterated from main_py.py (the Rosetta Code C solution is a SIMD macro library that needs its own header). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>

int main(void) {
    // Fixed-length array: assign values, change one, retrieve one.
    int array[2];
    array[0] = 1;
    array[1] = 3;
    array[0] = 2;
    printf("%d\n", array[0]);
    return 0;
}
