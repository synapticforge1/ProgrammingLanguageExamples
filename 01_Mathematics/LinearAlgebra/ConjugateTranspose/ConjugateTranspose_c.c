#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <complex.h>

#define EPS 1e-14

typedef double complex cmplx;

int allsame(int *vector, int size) {
    for (int i = 1; i < size; i++) {
        if (vector[i] != vector[0]) return 0;
    }
    return 1;
}

int allnearsame(cmplx *vector, int size) {
    for (int i = 1; i < size; i++) {
        if (cabs(vector[0] - vector[i]) >= EPS) return 0;
    }
    return 1;
}

int isequal(cmplx **matrices[], int count, int rows, int cols) {
    int *x = malloc(count * sizeof(int));
    int *y = malloc(count * sizeof(int));
    for (int i = 0; i < count; i++) {
        x[i] = rows;
        y[i] = cols;
    }
    if (!allsame(x, count) || !allsame(y, count)) {
        free(x);
        free(y);
        return 0;
    }
    free(x);
    free(y);
    for (int s = 0; s < rows; s++) {
        for (int t = 0; t < cols; t++) {
            cmplx *vector = malloc(count * sizeof(cmplx));
            for (int i = 0; i < count; i++) {
                vector[i] = matrices[i][s][t];
            }
            if (!allnearsame(vector, count)) {
                free(vector);
                return 0;
            }
            free(vector);
        }
    }
    return 1;
}

void conjugate_transpose(cmplx **m, cmplx **result, int rows, int cols) {
    for (int i = 0; i < cols; i++) {
        for (int j = 0; j < rows; j++) {
            result[i][j] = conj(m[j][i]);
        }
    }
}

void mmul(cmplx **ma, cmplx **mb, cmplx **result, int rowsA, int colsA, int colsB) {
    for (int i = 0; i < rowsA; i++) {
        for (int j = 0; j < colsB; j++) {
            result[i][j] = 0;
            for (int k = 0; k < colsA; k++) {
                result[i][j] += ma[i][k] * mb[k][j];
            }
        }
    }
}

void mi(cmplx **m, int size) {
    for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
            m[i][j] = 0;
        }
        m[i][i] = 1;
    }
}

int ishermitian(cmplx **m, cmplx **ct, int size) {
    cmplx **matrices[2] = {m, ct};
    return isequal(matrices, 2, size, size);
}

int isnormal(cmplx **m, cmplx **ct, int size) {
    cmplx **product1 = malloc(size * sizeof(cmplx *));
    cmplx **product2 = malloc(size * sizeof(cmplx *));
    for (int i = 0; i < size; i++) {
        product1[i] = malloc(size * sizeof(cmplx));
        product2[i] = malloc(size * sizeof(cmplx));
    }
    mmul(m, ct, product1, size, size, size);
    mmul(ct, m, product2, size, size, size);
    cmplx **matrices[2] = {product1, product2};
    int result = isequal(matrices, 2, size, size);
    for (int i = 0; i < size; i++) {
        free(product1[i]);
        free(product2[i]);
    }
    free(product1);
    free(product2);
    return result;
}

int isunitary(cmplx **m, cmplx **ct, int size) {
    cmplx **mct = malloc(size * sizeof(cmplx *));
    cmplx **ctm = malloc(size * sizeof(cmplx *));
    cmplx **ident = malloc(size * sizeof(cmplx *));
    for (int i = 0; i < size; i++) {
        mct[i] = malloc(size * sizeof(cmplx));
        ctm[i] = malloc(size * sizeof(cmplx));
        ident[i] = malloc(size * sizeof(cmplx));
    }
    mmul(m, ct, mct, size, size, size);
    mmul(ct, m, ctm, size, size, size);
    mi(ident, size);
    cmplx **matrices[3] = {mct, ctm, ident};
    int result = isequal(matrices, 3, size, size);
    for (int i = 0; i < size; i++) {
        free(mct[i]);
        free(ctm[i]);
        free(ident[i]);
    }
    free(mct);
    free(ctm);
    free(ident);
    return result;
}

void printm(const char *comment, cmplx **m, int rows, int cols) {
    printf("%s\n", comment);
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            printf("%g%+gi ", creal(m[i][j]), cimag(m[i][j]));
        }
        printf("\n");
    }
}

int main() {
    // Define and initialize matrices here
    // Call the functions and print the results as needed
    // Example usage of the functions is omitted for brevity
    return 0;
}


