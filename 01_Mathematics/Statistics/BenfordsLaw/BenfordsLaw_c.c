#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>

double expected[9];

void init_expected() {
    for (int d = 1; d <= 9; d++) {
        expected[d - 1] = log10(1 + 1.0 / d);
    }
}

void fib(int n, int *result) {
    int a = 1, b = 1, c, i;
    for (i = 0; i < n; i++) {
        result[i] = a;
        c = a + b;
        a = b;
        b = c;
    }
}

void power_of_threes(int n, int *result) {
    for (int k = 0; k < n; k++) {
        result[k] = (int)pow(3, k);
    }
}

int head(int number) {
    while (number >= 10) {
        number /= 10;
    }
    return number;
}

void show_dist(const char *title, int *sequence, int size) {
    int c[9] = {0};
    for (int i = 0; i < size; i++) {
        int h = head(sequence[i]);
        if (h >= 1 && h <= 9) {
            c[h - 1]++;
        }
    }
    int total = 0;
    for (int i = 0; i < 9; i++) {
        total += c[i];
    }
    printf("\n%s Benford's deviation\n", title);
    for (int i = 0; i < 9; i++) {
        double r = c[i] / (double)total;
        printf("%5.1f%% %5.1f%%  %5.1f%%\n", r * 100., expected[i] * 100., fabs(r - expected[i]) * 100.);
    }
}

int rand1000() {
    return rand() % 9999 + 1;
}

int main() {
    srand(time(NULL));
    init_expected();

    int fib_sequence[1000];
    fib(1000, fib_sequence);
    show_dist("fibbed", fib_sequence, 1000);

    int threes_sequence[1000];
    power_of_threes(1000, threes_sequence);
    show_dist("threes", threes_sequence, 1000);

    int random_sequence[10000];
    for (int i = 0; i < 10000; i++) {
        random_sequence[i] = rand1000();
    }
    show_dist("random", random_sequence, 10000);

    return 0;
}