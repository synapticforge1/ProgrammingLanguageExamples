#include <stdio.h>
#include <math.h>

int main() {
    double e0 = 0;
    double e = 2;
    int n = 0;
    double fact = 1;
    while(e - e0 > 1e-15) {
        e0 = e;
        n += 1;
        fact *= 2 * n * (2 * n + 1);
        e += (2. * n + 2) / fact;
    }
    printf("Computed e = %f\n", e);
    printf("Real e = %f\n", M_E);
    printf("Error = %f\n", M_E - e);
    printf("Number of iterations = %d\n", n);
    return 0;
}