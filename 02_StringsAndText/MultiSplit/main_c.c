// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

static int first;

static void comma(void)
{
	if (!first) printf(", ");
	first = 0;
}

static void text(const char *s, int n)
{
	comma();
	printf("'%.*s'", n, s);
}

void parse_sep(const char *str, const char *const *pat, int len)
{
	int i, slen;
	const char *base = str, *start = str;
	first = 1;
	putchar('[');
	while (*str != '\0') {
		for (i = 0; i < len; i++) {
			slen = strlen(pat[i]);
			if (strncmp(str, pat[i], slen)) continue;
			if (str > start) text(start, (int)(str - start));
			comma();
			printf("(%d, %d)", i, (int)(str - base));
			str += slen;
			start = str;
			break;
		}
		if (i == len) str++;
	}
	if (str > start) text(start, (int)(str - start));
	puts("]");
}

int main()
{
	const char *seps1[] = { "==", "!=", "=" };
	const char *seps2[] = { "!=", "==", "=" };
	parse_sep("a!===b=!=c", seps1, 3);
	parse_sep("a!===b=!=c", seps2, 3);

	return 0;
}
