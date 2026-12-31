// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (adds the parenthesization listing of main_py.py). See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <limits.h>
#include <stdlib.h>
#include <string.h>

int **m;
int **s;

void optimal_matrix_chain_order(int *dims, int n) {
    int len, i, j, k, temp, cost;
    n--;
    m = (int **)malloc(n * sizeof(int *));
    for (i = 0; i < n; ++i) {
        m[i] = (int *)calloc(n, sizeof(int));
    }

    s = (int **)malloc(n * sizeof(int *));
    for (i = 0; i < n; ++i) {
        s[i] = (int *)calloc(n, sizeof(int));
    }

    for (len = 1; len < n; ++len) {
        for (i = 0; i < n - len; ++i) {
            j = i + len;
            m[i][j] = INT_MAX;
            for (k = i; k < j; ++k) {
                temp = dims[i] * dims[k + 1] * dims[j + 1];
                cost = m[i][k] + m[k + 1][j] + temp;
                if (cost < m[i][j]) {
                    m[i][j] = cost;
                    s[i][j] = k;
                }
            }
        }
    }
}

void print_optimal_chain_order(int i, int j) {
    if (i == j)
        printf("%c", i + 65);
    else {
        printf("(");
        print_optimal_chain_order(i, s[i][j]);
        print_optimal_chain_order(s[i][j] + 1, j);
        printf(")");
    }
}

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
typedef struct { char **v; int n, cap; } List;

void push(List *l, char *x) {
    if (l->n == l->cap) {
        l->cap = l->cap ? l->cap * 2 : 8;
        l->v = (char **)realloc(l->v, l->cap * sizeof(char *));
    }
    l->v[l->n++] = x;
}

List aux(int n, int k) {
    List r = {0, 0, 0};
    char buf[16];
    if (n == 1) {
        sprintf(buf, "%d", k);
        push(&r, strdup(buf));
    } else if (n == 2) {
        sprintf(buf, "[%d, %d]", k, k + 1);
        push(&r, strdup(buf));
    } else {
        for (int i = 1; i < n; i++) {
            List a = aux(i, k), b = aux(n - i, k + i);
            for (int x = 0; x < a.n; x++)
                for (int y = 0; y < b.n; y++) {
                    char *t = (char *)malloc(strlen(a.v[x]) + strlen(b.v[y]) + 5);
                    sprintf(t, "[%s, %s]", a.v[x], b.v[y]);
                    push(&r, t);
                }
        }
    }
    return r;
}

int main() {
    int i, j, n;
    int a1[4]  = {5, 6, 3, 1};
    int a2[13] = {1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2};
    int a3[12] = {1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10};
    int *dims_list[3] = {a1, a2, a3};
    int sizes[3] = {4, 13, 12};
    List l = aux(4, 0);
    for (i = 0; i < l.n; ++i) printf("%s\n", l.v[i]);
    printf("\n");
    for (i = 0; i < 3; ++i) {
        printf("Dims  : [");
        n = sizes[i];
        for (j = 0; j < n; ++j) {
            printf("%d", dims_list[i][j]);
            if (j < n - 1) printf(", "); else printf("]\n");
        }
        optimal_matrix_chain_order(dims_list[i], n);
        printf("Order : ");
        print_optimal_chain_order(0, n - 2);
        printf("\nCost  : %d\n\n", m[0][n - 2]);
        for (j = 0; j <= n - 2; ++j) free(m[j]);
        free(m);
        for (j = 0; j <= n - 2; ++j) free(s[j]);
        free(s);
    }
    return 0;
}
