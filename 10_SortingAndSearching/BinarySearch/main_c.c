// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

int bsearch_i (int *a, int n, int x) {
    int i = 0, j = n - 1;
    while (i <= j) {
        int k = i + ((j - i) / 2);
        if (a[k] == x) {
            return k;
        }
        else if (a[k] < x) {
            i = k + 1;
        }
        else {
            j = k - 1;
        }
    }
    return -1;
}

int bsearch_r (int *a, int x, int i, int j) {
    if (j < i) {
        return -1;
    }
    int k = i + ((j - i) / 2);
    if (a[k] == x) {
        return k;
    }
    else if (a[k] < x) {
        return bsearch_r(a, x, k + 1, j);
    }
    else {
        return bsearch_r(a, x, i, k - 1);
    }
}

static void report(int x, int i) {
    if (i >= 0)
      printf("%d is at index %d.\n", x, i);
    else
      printf("%d is not found.\n", x);
}

int main () {
    int a[] = {-31, 0, 1, 2, 2, 4, 65, 83, 99, 782};
    int n = sizeof a / sizeof a[0];
    report(2, bsearch_i(a, n, 2));
    report(782, bsearch_i(a, n, 782));
    report(5, bsearch_r(a, 5, 0, n - 1));
    report(-31, bsearch_r(a, -31, 0, n - 1));
    return 0;
}
