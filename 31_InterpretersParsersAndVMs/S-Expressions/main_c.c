// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <ctype.h>
#include <string.h>

enum { S_NONE, S_LIST, S_STRING, S_SYMBOL };

typedef struct {
	int type;
	size_t len;
	void *buf;
} s_expr, *expr;

void whine(const char *s)
{
	fprintf(stderr, "parse error before ==>%.10s\n", s);
}

expr parse_string(const char *s, char **e)
{
	expr ex = calloc(sizeof(s_expr), 1);
	char buf[256] = {0};
	int i = 0;

	while (*s) {
		if (i >= 256) {
			fprintf(stderr, "string too long:\n");
			whine(s);
			goto fail;
		}
		switch (*s) {
		case '\\':
			switch (*++s) {
			case '\\':
			case '"':	buf[i++] = *s++;
					continue;

			default:	whine(s);
					goto fail;
			}
		case '"':	goto success;
		default:	buf[i++] = *s++;
		}
	}
fail:
	free(ex);
	return 0;

success:
	*(const char **)e = s + 1;
	ex->type = S_STRING;
	ex->buf = strdup(buf);
	ex->len = strlen(buf);
	return ex;
}

expr parse_symbol(const char *s, char **e)
{
	expr ex = calloc(sizeof(s_expr), 1);
	char buf[256] = {0};
	int i = 0;

	while (*s) {
		if (i >= 256) {
			fprintf(stderr, "symbol too long:\n");
			whine(s);
			goto fail;
		}
		if (isspace(*s)) goto success;
		if (*s == ')' || *s == '(') {
			s--;
			goto success;
		}

		switch (*s) {
		case '\\':
			switch (*++s) {
			case '\\': case '"': case '(': case ')':
					buf[i++] = *s++;
					continue;
			default:	whine(s);
					goto fail;
			}
		case '"':	whine(s);
				goto success;
		default:	buf[i++] = *s++;
		}
	}
fail:
	free(ex);
	return 0;

success:
	*(const char **)e = s + 1;
	ex->type = S_SYMBOL;
	ex->buf = strdup(buf);
	ex->len = strlen(buf);
	return ex;
}

void append(expr list, expr ele)
{
	list->buf = realloc(list->buf, sizeof(expr) * ++list->len);
	((expr*)(list->buf))[list->len - 1] = ele;
}

expr parse_list(const char *s, char **e)
{
	expr ex = calloc(sizeof(s_expr), 1), chld;
	char *next;

	ex->len = 0;

	while (*s) {
		if (isspace(*s)) {
			s++;
			continue;
		}

		switch (*s) {
		case '"':
			chld = parse_string(s+1, &next);
			if (!chld) goto fail;
			append(ex, chld);
			s = next;
			continue;
		case '(':
			chld = parse_list(s+1, &next);
			if (!chld) goto fail;
			append(ex, chld);
			s = next;
			continue;
		case ')':
			goto success;

		default:
			chld = parse_symbol(s, &next);
			if (!chld) goto fail;
			append(ex, chld);
			s = next;
			continue;
		}
	}

fail:
	whine(s);
	free(ex);
	return 0;

success:
	*(const char **)e = s+1;
	ex->type = S_LIST;
	return ex;
}

expr parse_term(const char *s, char **e)
{
	while (*s) {
		if (isspace(*s)) {
			s++;
			continue;
		}
		switch(*s) {
		case '(':
			return parse_list(s+1, e);
		case '"':
			return parse_string(s+1, e);
		default:
			return parse_symbol(s+1, e);
		}
	}
	return 0;
}

// A symbol that is a whole number: *isint says whether it prints as an int (Python turns 4.0 into 4).
int is_number(const char *s, double *v, int *isint)
{
	char *end;
	if (!(isdigit((unsigned char)s[0]) || (s[0] == '-' && isdigit((unsigned char)s[1])))) return 0;
	*v = strtod(s, &end);
	if (*end) return 0;
	*isint = (*v == (double)(long long)*v);
	return 1;
}

// The shortest %g text that reads back as the same double, as Python prints a float.
void print_double(double v)
{
	char b[40];
	for (int p = 1; p <= 17; p++) {
		snprintf(b, sizeof b, "%.*g", p, v);
		if (strtod(b, 0) == v) break;
	}
	fputs(b, stdout);
}

void print_number(double v, int isint)
{
	if (isint) printf("%lld", (long long)v);
	else print_double(v);
}

// The parsed list as Python prints it: strings and symbols in single quotes, numbers bare.
void print_repr(expr e)
{
	int i;
	double v;
	int isint;
	if (!e) return;
	if (e->type == S_LIST) {
		putchar('[');
		for (i = 0; i < e->len; i++) {
			if (i) fputs(", ", stdout);
			print_repr(((expr*)e->buf)[i]);
		}
		putchar(']');
	} else if (e->type == S_SYMBOL && is_number(e->buf, &v, &isint)) {
		print_number(v, isint);
	} else {
		printf("'%s'", (char*)e->buf);
	}
}

// The list written back on one line; strings that hold white space or parentheses are quoted.
void print_expr(expr e)
{
	int i;
	double v;
	int isint;
	if (!e) return;
	if (e->type == S_LIST) {
		putchar('(');
		for (i = 0; i < e->len; i++) {
			if (i) putchar(' ');
			print_expr(((expr*)e->buf)[i]);
		}
		putchar(')');
	} else if (e->type == S_SYMBOL && is_number(e->buf, &v, &isint)) {
		print_number(v, isint);
	} else if (e->type == S_STRING && strpbrk(e->buf, " \t\r\n()")) {
		printf("\"%s\"", (char*)e->buf);
	} else {
		fputs(e->buf, stdout);
	}
}

int main()
{
	char *next;
	const char *in = " ( ( data \"quoted data\" 123 4.5)\n"
			"         (data (123 (4.5) \"(more\" \"data)\")))";

	expr x = parse_term(in, &next);

	printf("Input S-expression: '");
	for (const char *p = in; *p; p++) {
		if (*p == '\n') fputs("\\n", stdout);
		else putchar(*p);
	}
	printf("'\n\nParsed to Python: ");
	print_repr(x);
	printf("\n\nThen back to: '");
	print_expr(x);
	printf("'\n");
	return 0;
}
