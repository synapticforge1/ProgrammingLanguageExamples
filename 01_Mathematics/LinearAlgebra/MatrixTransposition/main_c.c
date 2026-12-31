// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
#include <stdio.h>

void transpose(void *dest, void *src, int src_h, int src_w)
{
	int i, j;
	double (*d)[src_h] = dest, (*s)[src_w] = src;
	for (i = 0; i < src_h; i++)
		for (j = 0; j < src_w; j++)
			d[j][i] = s[i][j];
}

void print_matrix(const char *label, void *m, int h, int w)
{
	int i, j;
	double (*p)[w] = m;
	printf("%s:\n", label);
	for (i = 0; i < h; i++) {
		printf("  [");
		for (j = 0; j < w; j++)
			printf("%g%s", p[i][j], j == w - 1 ? "]\n" : ", ");
	}
	printf("\n");
}

int main()
{
	double a[3][3] = {{ 1, 2, 3 },
			  { 4, 5, 6 },
			  { 7, 8, 9 }};
	double b[3][3];
	print_matrix("Original", a, 3, 3);
	transpose(b, a, 3, 3);
	print_matrix("Transposed", b, 3, 3);
	return 0;
}
