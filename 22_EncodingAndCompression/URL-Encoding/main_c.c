// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (URL-Encoding_c.c), adapted to the shared test data (only 0-9, A-Z and a-z stay unescaped; a space is %20). See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <ctype.h>

char rfc3986[256] = {0};

/* caller responsible for memory */
void encode(const char *s, char *enc, char *tb)
{
	for (; *s; s++) {
		unsigned char c = (unsigned char)*s;
		if (tb[c]) sprintf(enc, "%c", tb[c]);
		else       sprintf(enc, "%%%02X", c);
		while (*++enc);
	}
}

int main()
{
	const char *urls[] = {"http://foo bar/", "Hello, World! ~-._*'()+ é€"};
	char enc[256];

	int i;
	for (i = 0; i < 256; i++) {
		rfc3986[i] = isalnum(i)
			? i : 0;
	}

	for (int k = 0; k < 2; k++) {
		encode(urls[k], enc, rfc3986);
		puts(enc);
	}

	return 0;
}
