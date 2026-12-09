#include <stdio.h>
#include <math.h>

double test_func(double x) {
    return cos(x);
}

double mapper(double x, double min_x, double max_x, double min_to, double max_to) {
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
}

void cheb_coef(double (*func)(double), int n, double min, double max, double *coef) {
    for (int i = 0; i < n; i++) {
        coef[i] = 0.0;
    }
    for (int i = 0; i < n; i++) {
        double f = func(mapper(cos(M_PI * (i + 0.5) / n), -1, 1, min, max)) * 2 / n;
        for (int j = 0; j < n; j++) {
            coef[j] += f * cos(M_PI * j * (i + 0.5) / n);
        }
    }
}

double cheb_approx(double x, int n, double min, double max, double *coef) {
    double a = 1;
    double b = mapper(x, min, max, -1, 1);
    double c = NAN;
    double res = coef[0] / 2 + coef[1] * b;
    x = 2 * b;
    int i = 2;
    while (i < n) {
        c = x * b - a;
        res += coef[i] * c;
        a = b;
        b = c;
        i++;
    }
    return res;
}

int main() {
    int N = 10;
    double min = 0;
    double max = 1;
    double c[N];
    cheb_coef(test_func, N, min, max, c);
    printf("Coefficients:\n");
    for (int i = 0; i < N; i++) {
        printf("\t% lg\n", c[i]);
    }
    printf("\n\nApproximation:\n\t x \t func(x) \t approx \t diff\n");
    for (int i = 0; i < 20; i++) {
        double x = mapper(i, 0.0, 20.0, min, max);
        double f = test_func(x);
        double approx = cheb_approx(x, N, min, max, c);
        printf("\t%1.3f \t%10.10f \t%10.10f \t% 4.2e\n", x, f, approx, approx - f);
    }
    return 0;
}