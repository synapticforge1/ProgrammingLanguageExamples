// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>

int circle_sort_inner(int *start, int *end)
{
	int *p, *q, t, swapped;

	if (start == end) return 0;

	// funny "||" on next line is for the center element of odd-lengthed array
	for (swapped = 0, p = start, q = end; p<q || (p==q && ++q); p++, q--)
		if (*p > *q)
			t = *p, *p = *q, *q = t, swapped = 1;

	// q == p-1 at this point
	return swapped | circle_sort_inner(start, q) | circle_sort_inner(p, end);
}

void sort_array(int *x, int n)
{
	while (circle_sort_inner(x, x + (n - 1))) {}
}

static void show(const int *a, int n) {
    for (int i = 0; i < n; i++)
        printf("%d%s", a[i], i == n - 1 ? "\n" : " ");
}

int main(void) {
    int a[] = {5, -1, 101, -4, 0, 1, 8, 6, 2, 3};
    int n = sizeof a / sizeof a[0];
    show(a, n);
    sort_array(a, n);
    show(a, n);
    return 0;
}
