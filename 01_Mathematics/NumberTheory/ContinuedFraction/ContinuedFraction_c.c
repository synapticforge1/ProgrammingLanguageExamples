#include <stdio.h>
#include <stdlib.h>

typedef struct {
    long long numerator;
    long long denominator;
} Fraction;

Fraction fsqrt2(int n) {
    Fraction result;
    result.numerator = (n > 0) ? 2 : 1;
    result.denominator = 1;
    return result;
}

Fraction fnapier(int n) {
    Fraction result;
    result.numerator = (n > 0) ? n : 2;
    result.denominator = (n > 1) ? (n - 1) : 1;
    return result;
}

Fraction fpi(int n) {
    Fraction result;
    result.numerator = (n > 0) ? 6 : 3;
    result.denominator = (2 * n - 1) * (2 * n - 1);
    return result;
}

double calc(Fraction (*fun)(int), int n) {
    double temp = 0.0;
    for (int ni = n + 1; ni > 0; ni--) {
        Fraction frac = fun(ni);
        temp = (double)frac.denominator / (frac.numerator + temp);
    }
    Fraction first = fun(0);
    return first.numerator + temp;
}

int main() {
    printf("%.50f\n", calc(fsqrt2, 200));
    printf("%.50f\n", calc(fnapier, 200));
    printf("%.50f\n", calc(fpi, 200));
    return 0;
}