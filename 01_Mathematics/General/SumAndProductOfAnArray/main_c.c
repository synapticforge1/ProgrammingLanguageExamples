/* Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array */
/* Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (c.c), adapted to the shared test data. See ATTRIBUTION.md. */
#include <stdio.h>

int main(void) {
    /* using pointer arithmetic (because we can, I guess) */
    int arg[] = { 1,2,3,4 };
    int arg_length = sizeof(arg)/sizeof(arg[0]);
    int *end = arg + arg_length;
    int sum = 0, prod = 1;
    int *p;

    for (p = arg; p!=end; ++p) {
       sum += *p;
       prod *= *p;
    }
    printf("%d\n%d\n", sum, prod);
    return 0;
}
