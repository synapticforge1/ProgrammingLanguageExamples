/* Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
#include <stdio.h>

typedef enum { t_F = -1, t_M, t_T } trit;

trit t_not  (trit a) { return -a; }
trit t_and  (trit a, trit b) { return a < b ? a : b; }
trit t_or   (trit a, trit b) { return a > b ? a : b; }
trit t_eq   (trit a, trit b) { return a * b; }
trit t_xor  (trit a, trit b) { return t_not(t_eq(a, b)); }
char t_s(trit a) { return "F?T"[a + 1]; }

/* names as the other languages print them: operands padded to five columns */
const char *t_pad(trit a) { return a == t_F ? "FALSE" : a == t_T ? "TRUE " : "MAYBE"; }
const char *t_res(trit a) { return a == t_F ? "FALSE" : a == t_T ? "TRUE" : "MAYBE"; }

trit vals[3] = { t_F, t_T, t_M };

void show_op(trit (*f)(trit, trit), const char *name, char sym) {
	int i, j;
	printf("\nTrit logical %s, '%c'\n", name, sym);
	for (i = 0; i < 3; i++)
		for (j = 0; j < 3; j++)
			printf("  %s %c %s = %s\n", t_pad(vals[i]), sym, t_pad(vals[j]), t_res(f(vals[i], vals[j])));
}

int main(void)
{
	int i;

	printf("\nTrit logical inverse, '~'\n");
	for (i = 0; i < 3; i++) printf("  ~%s = %s\n", t_pad(vals[i]), t_res(t_not(vals[i])));

	show_op(t_and, "and", '&');
	show_op(t_or,  "or", '|');
	show_op(t_xor, "exclusive-or", '^');

	return 0;
}
