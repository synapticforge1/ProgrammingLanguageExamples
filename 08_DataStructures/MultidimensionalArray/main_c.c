// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code C solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>

/* A 2-D array kept in one flat block; "fortran" selects column-major (order='F') storage. */
typedef struct {
    int data[4];
    int rows, cols;
    int fortran;
} Matrix;

static int index_of(const Matrix *m, int i, int j) {
    return m->fortran ? j * m->rows + i : i * m->cols + j;
}

static int get(const Matrix *m, int i, int j) {
    return m->data[index_of(m, i, j)];
}

static void print_matrix(const char *name, const Matrix *m) {
    printf("%s:\n[", name);
    for (int i = 0; i < m->rows; i++) {
        printf(i == 0 ? "[" : " [");
        for (int j = 0; j < m->cols; j++) printf(j == 0 ? "%d" : " %d", get(m, i, j));
        printf(i == m->rows - 1 ? "]]\n\n" : "]\n");
    }
}

static void print_vec(const char *title, const int *v, int n) {
    printf("%s:\n[", title);
    for (int k = 0; k < n; k++) printf(k == 0 ? "%d" : " %d", v[k]);
    printf("]\n");
}

/* a.reshape(-1): row by row (C order) */
static void reshape(const Matrix *m, int *out) {
    int k = 0;
    for (int i = 0; i < m->rows; i++)
        for (int j = 0; j < m->cols; j++) out[k++] = get(m, i, j);
}

/* a.reshape(-1, order='F'): column by column */
static void reshape_order_f(const Matrix *m, int *out) {
    int k = 0;
    for (int j = 0; j < m->cols; j++)
        for (int i = 0; i < m->rows; i++) out[k++] = get(m, i, j);
}

int main(void) {
    Matrix a = {{1, 2, 3, 4}, 2, 2, 0};   /* stored 1 2 3 4, row-major */
    Matrix b = {{1, 3, 2, 4}, 2, 2, 1};   /* same values, stored column-major */
    int out[4];

    print_matrix("a", &a);
    print_matrix("b", &b);
    reshape(&a, out);
    print_vec("reshaped a", out, 4);
    printf("\n");
    reshape(&b, out);
    print_vec("reshaped b", out, 4);
    printf("\n");
    reshape_order_f(&b, out);
    print_vec("reshaped b order a", out, 4);
    return 0;
}
