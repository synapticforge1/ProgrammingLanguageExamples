// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (URL-Decoding_c.c), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

static inline int ishex(int x)
{
	return	(x >= '0' && x <= '9')	||
		(x >= 'a' && x <= 'f')	||
		(x >= 'A' && x <= 'F');
}

int decode(const char *s, char *dec)
{
	char *o;
	const char *end = s + strlen(s);
	int c;

	for (o = dec; s <= end; o++) {
		c = *s++;
		if (c == '+') c = ' ';
		else if (c == '%' && (	!ishex(*s++)	||
					!ishex(*s++)	||
					!sscanf(s - 2, "%2x", &c)))
			return -1;

		if (dec) *o = c;
	}

	return o - dec;
}

int main()
{
	const char *urls[] = {"http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"};
	for (int k = 0; k < 3; k++) {
		const char *url = urls[k];
		char out[strlen(url) + 1];

		puts(decode(url, out) < 0 ? "bad string" : out);
	}

	return 0;
}
