// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its struct return, with a struct of the two values.
#include <stdio.h>

typedef struct {
    int sum, difference;
} Result;

Result addsub(int x, int y) {
    return (Result) {
        .sum = x + y,
        .difference = x - y,
    };
}

int main() {
    Result r = addsub(33, 12);
    printf("33 + 12 = %d\n", r.sum);
    printf("33 - 12 = %d\n", r.difference);
    return 0;
}
