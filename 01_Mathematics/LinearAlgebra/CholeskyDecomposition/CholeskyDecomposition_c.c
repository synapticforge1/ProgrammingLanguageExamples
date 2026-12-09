#include <stdio.h>
#include <math.h>
#include <stdlib.h>

void Print(double** a, int n) {
    for (int r = 0; r < n; r++) {
        for (int c = 0; c < n; c++) {
            printf("%9.5f,", a[r][c]);
        }
        printf("\n");
    }
}

double** Cholesky(double** a, int n) {
    double** ret = (double**)malloc(n * sizeof(double*));
    for (int i = 0; i < n; i++) {
        ret[i] = (double*)calloc(n, sizeof(double));
    }

    for (int r = 0; r < n; r++) {
        for (int c = 0; c <= r; c++) {
            if (c == r) {
                double sum = 0;
                for (int j = 0; j < c; j++) {
                    sum += ret[c][j] * ret[c][j];
                }
                ret[c][c] = sqrt(a[c][c] - sum);
            } else {
                double sum = 0;
                for (int j = 0; j < c; j++)
                    sum += ret[r][j] * ret[c][j];
                ret[r][c] = 1.0 / ret[c][c] * (a[r][c] - sum);
            }
        }
    }
    return ret;
}

int main() {
    int n1 = 3;
    double** test1 = (double**)malloc(n1 * sizeof(double*));
    for (int i = 0; i < n1; i++) {
        test1[i] = (double*)malloc(n1 * sizeof(double));
    }
    test1[0][0] = 25; test1[0][1] = 15; test1[0][2] = -5;
    test1[1][0] = 15; test1[1][1] = 18; test1[1][2] = 0;
    test1[2][0] = -5; test1[2][1] = 0; test1[2][2] = 11;

    int n2 = 4;
    double** test2 = (double**)malloc(n2 * sizeof(double*));
    for (int i = 0; i < n2; i++) {
        test2[i] = (double*)malloc(n2 * sizeof(double));
    }
    test2[0][0] = 18; test2[0][1] = 22; test2[0][2] = 54; test2[0][3] = 42;
    test2[1][0] = 22; test2[1][1] = 70; test2[1][2] = 86; test2[1][3] = 62;
    test2[2][0] = 54; test2[2][1] = 86; test2[2][2] = 174; test2[2][3] = 134;
    test2[3][0] = 42; test2[3][1] = 62; test2[3][2] = 134; test2[3][3] = 106;

    double** chol1 = Cholesky(test1, n1);
    double** chol2 = Cholesky(test2, n2);

    printf("Test 1:\n");
    Print(test1, n1);
    printf("\nLower Cholesky 1:\n");
    Print(chol1, n1);
    printf("\nTest 2:\n");
    Print(test2, n2);
    printf("\nLower Cholesky 2:\n");
    Print(chol2, n2);

    // Free allocated memory
    for (int i = 0; i < n1; i++) {
        free(test1[i]);
        free(chol1[i]);
    }
    free(test1);
    free(chol1);

    for (int i = 0; i < n2; i++) {
        free(test2[i]);
        free(chol2[i]);
    }
    free(test2);
    free(chol2);

    return 0;
}