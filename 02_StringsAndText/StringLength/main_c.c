// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Adapted from the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (_c.c), updated to count characters with a locale-independent UTF-8 byte scan instead of mbstowcs. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

/* count code points: every byte except UTF-8 continuation bytes (10xxxxxx) starts one */
static int char_length(const char *s)
{
	int n = 0;
	for (; *s; s++)
		if (((unsigned char)*s & 0xC0) != 0x80)
			n++;
	return n;
}

int main(void)
{
	const char *strings[] = { "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" };
	for (int i = 0; i < 3; i++)
		printf("%s: %d bytes, %d characters\n", strings[i], (int)strlen(strings[i]), char_length(strings[i]));
	return 0;
}
