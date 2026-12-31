// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: ".0" on whole numbers, fewest decimals that round-trip). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// fewest decimals ("%.*f") that read back as the same double, with ".0" on a whole number (like Python's repr)
void fmt(double x, char *buf) {
    for (int p = 0; p <= 17; ++p) {
        snprintf(buf, 32, "%.*f", p, x);
        if (strtod(buf, NULL) == x) break;
    }
    if (!strchr(buf, '.')) strcat(buf, ".0");
}

void centroid(int n, int d, double pts[n][d]) {
    int i, j;
    char s[32];
    double ctr[d];
    for (j = 0; j < d; ++j) {
        ctr[j] = 0.0;
        for (i = 0; i < n; ++i) {
            ctr[j] += pts[i][j];
        }
        ctr[j] /= n;
    }
    printf("{");
    for (i = 0; i < n; ++i) {
        printf("{");
        for (j = 0; j < d; ++j) {
            fmt(pts[i][j], s);
            printf("%s", s);
            if (j < d -1) printf(", ");
        }
        printf("}");
        if (i < n - 1) printf(", ");
    }
    printf("} => Centroid: {");
    for (j = 0; j < d; ++j) {
        fmt(ctr[j], s);
        printf("%s", s);
        if (j < d-1) printf(", ");
    }
    printf("}\n");
}

int main() {
    double pts1[3][1] = { {1}, {2}, {3} };
    double pts2[2][2] = { {8, 2}, {0, 0} };
    double pts3[2][3] = { {5, 5, 0}, {10, 10, 0} };
    double pts4[4][3] = { {1, 3.1, 6.5}, {-2, -5, 3.4}, {-7, -4, 9}, {2, 0, 3} };
    double pts5[4][5] = { {0, 0, 0, 0, 1}, {0, 0, 0, 1, 0}, {0, 0, 1, 0, 0}, {0, 1, 0, 0, 0} };

    centroid(3, 1, pts1);
    centroid(2, 2, pts2);
    centroid(2, 3, pts3);
    centroid(4, 3, pts4);
    centroid(4, 5, pts5);
    return 0;
}
