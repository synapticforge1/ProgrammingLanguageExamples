// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack is printed as main_py does: bottom first, as a list of floats in Python's repr (shortest text that
// reads back as the same double, with ".0" on whole numbers); fmt() finds that text.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

void die(const char *msg)
{
	fprintf(stderr, "%s", msg);
	abort();
}

#define MAX_D 256
double stack[MAX_D];
int depth;

void push(double v)
{
	if (depth >= MAX_D) die("stack overflow\n");
	stack[depth++] = v;
}

double pop()
{
	if (!depth) die("stack underflow\n");
	return stack[--depth];
}

void fmt(double v, char *out)
{
	int p;
	for (p = 1; p <= 17; p++) {
		sprintf(out, "%.*g", p, v);
		if (strtod(out, 0) == v) break;
	}
	if (!strpbrk(out, ".en")) strcat(out, ".0");
}

double rpn(char *s)
{
	double a, b;
	int i;
	char *e, *w = " \t\n\r\f", buf[40];

	for (s = strtok(s, w); s; s = strtok(0, w)) {
		printf("%s [", s);
		a = strtod(s, &e);
		if (e > s)		push(a);
#define binop(x) b = pop(), a = pop(), push(x)
		else if (*s == '+')	binop(a + b);
		else if (*s == '-')	binop(a - b);
		else if (*s == '*')	binop(a * b);
		else if (*s == '/')	binop(a / b);
		else if (*s == '^')	binop(pow(a, b));
#undef binop
		else {
			fprintf(stderr, "'%c': ", *s);
			die("unknown oeprator\n");
		}
		for (i = 0; i < depth; i++) {
			fmt(stack[i], buf);
			printf(i ? ", %s" : "%s", buf);
		}
		printf("]\n");
	}

	if (depth != 1) die("stack leftover\n");

	return pop();
}

int main(void)
{
	char s[] = "3 4 2 * 1 5 - 2 3 ^ ^ / +";
	rpn(s);
	return 0;
}
