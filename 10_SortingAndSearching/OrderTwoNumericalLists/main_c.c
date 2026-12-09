// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

int list_cmp(int *a, int la, int *b, int lb)
{
	int i, l = la;
	if (l > lb) l = lb;
	for (i = 0; i < l; i++) {
		if (a[i] == b[i]) continue;
		return (a[i] > b[i]) ? 1 : -1;
	}
	if (la == lb) return 0;
	return la > lb ? 1 : -1;
}

static void show(int idx, int *a, int n)
{
	printf("list%d : [", idx);
	for (int i = 0; i < n; i++) printf(i ? ", %d" : "%d", a[i]);
	printf("]\n");
}

int main(void)
{
	int l1[] = {1, 2, 3, 4, 5};
	int l2[] = {1, 2, 1, 5, 2, 2};
	int l3[] = {1, 2, 1, 5, 2};
	int l4[] = {1, 2, 1, 5, 2};
	int l5[] = {1, 2, 1, 3, 2};
	int l6[] = {1, 2, 0, 4, 4, 0, 0, 0};
	int l7[] = {1, 2, 0, 4, 4, 1, 0, 0};
	int *ls[] = {l1, l2, l3, l4, l5, l6, l7};
	int ns[] = {5, 6, 5, 5, 5, 8, 8};
	for (int i = 0; i < 7; i++) show(i + 1, ls[i], ns[i]);
	printf("\n");
	for (int i = 0; i < 6; i++)
		printf("list%d > list%d = %s\n", i + 1, i + 2,
		       list_cmp(ls[i], ns[i], ls[i + 1], ns[i + 1]) > 0 ? "True" : "False");
	return 0;
}
