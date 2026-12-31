// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, n = 1 to 5, each value rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <math.h>

// %.14g, plus ".0" on a whole number (Python's repr)
static void fmt(double x, char *buf)
{
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
}

int main()
{
	double a, c, s, PI2 = atan2(1, 1) * 8;
	int n, i;
	char b1[64], b2[64];

	for (n = 1; n < 6; n++) {
		printf("[");
		for (i = 0; i < n; i++) {
			c = s = 0;
			if (!i )		c =  1;
			else if(n == 4 * i)	s =  1;
			else if(n == 2 * i)	c = -1;
			else if(3 * n == 4 * i)	s = -1;
			else
				a = i * PI2 / n, c = cos(a), s = sin(a);

			if (fabs(c) < 1e-6) c = 0;
			if (fabs(s) < 1e-6) s = 0;

			if (!i) printf("1");
			else if (s == 0) { fmt(c, b1); printf("%s", b1); }
			else if (c == 0) { fmt(s, b1); printf("%si", b1); }
			else { fmt(c, b1); fmt(s, b2); printf("%s + %si", b1, b2); }
			printf(i == n - 1 ? "]\n" : ", ");
		}
	}

	return 0;
}
