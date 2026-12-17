// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to print more types. See ATTRIBUTION.md.
#include <stdio.h>
#include <stddef.h>
#include <stdint.h>

int main(void) {
    printf("An int contains %zu bytes.\n", sizeof(int));
    printf("A char contains %zu bytes.\n", sizeof(char));
    printf("A short contains %zu bytes.\n", sizeof(short));
    printf("A long contains %zu bytes.\n", sizeof(long));
    printf("A long long contains %zu bytes.\n", sizeof(long long));
    printf("A float contains %zu bytes.\n", sizeof(float));
    printf("A double contains %zu bytes.\n", sizeof(double));
    printf("A pointer contains %zu bytes.\n", sizeof(void *));
    printf("A size_t contains %zu bytes.\n", sizeof(size_t));
    int a = 1;
    printf("The variable a occupies %zu bytes.\n", sizeof a);
    printf("The expression 3*6 + 7.5 has %zu bytes.\n", sizeof(3 * 6 + 7.5));
    int arr[13];
    printf("An int[13] array occupies %zu bytes.\n", sizeof arr);
    return 0;
}
