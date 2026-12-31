// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

/* for ASCII only */
/* Note (ARM and RISC-V Linux): plain char is unsigned there and cannot hold -1, so the table is signed char. */
static signed char code[128] = { 0 };
void add_code(const char *s, int c)
{
	while (*s) {
		code[(int)*s] = code[0x20 ^ (int)*s] = c;
		s++;
	}
}

void init()
{
	static const char *cls[] =
		{ "AEIOU", "", "BFPV", "CGJKQSXZ", "DT", "L", "MN", "R", 0};
	int i;
	for (i = 0; cls[i]; i++)
		add_code(cls[i], i - 1);
}

/* returns a static buffer; user must copy if want to save
   result across calls */
const char* soundex(const char *s)
{
	static char out[5];
	int c, prev, i;

	out[0] = out[4] = 0;
	if (!s || !*s) return out;

	out[0] = toupper((unsigned char)*s++);

	/* first letter, though not coded, can still affect next letter: Pfister */
	prev = code[(int)out[0]];
	for (i = 1; *s && i < 4; s++) {
		if ((c = code[(int)*s]) == prev) continue;

		if (c == -1) prev = 0;	/* vowel as separator */
		else if (c > 0) {
			out[i++] = c + '0';
			prev = c;
		}
	}
	while (i < 4) out[i++] = '0';
	return out;
}

int main()
{
	int i;
	const char *sdx, *names[][2] = {
		{"Ashcraft",  "A261"},
		{"Ashcroft",  "A261"},
		{"Gauss",     "G200"},
		{"Ghosh",     "G200"},
		{"Hilbert",   "H416"},
		{"Heilbronn", "H416"},
		{"Lee",       "L000"},
		{"Lloyd",     "L300"},
		{"Moses",     "M220"},
		{"Pfister",   "P236"},
		{"Robert",    "R163"},
		{"Rupert",    "R163"},
		{"Rubin",     "R150"},
		{"Tymczak",   "T522"},
		{"Soundex",   "S532"},
		{"Example",   "E251"},
		{0, 0}
	};

	init();

	for (i = 0; names[i][0]; i++) {
		sdx = soundex(names[i][0]);
		printf("%-9s -> %s -> %s\n", names[i][0], names[i][1], strcmp(sdx, names[i][1]) ? "false" : "true");
	}

	return 0;
}
