// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (the Rosetta Code C solution needs libxml2, which zig's C toolchain does not have). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A small hand-written tag search (plain elements and attributes only) stands in for the three XPath queries.
// getdoc keeps the name of the Rosetta Code solution and reads the file into one buffer.
// Changed (D99): values are cut to the size of their buffer, and a file without an item, a closing quote or a closing bracket is handled.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *getdoc(const char *docname) {
	FILE *f = fopen(docname, "rb");
	if (!f) return NULL;
	char *buf = malloc(1 << 16);
	size_t n = fread(buf, 1, (1 << 16) - 1, f);
	buf[n] = 0;
	fclose(f);
	return buf;
}

// The next "<tag" start tag at or after `from`; the name must end there (space, '>' or '/').
const char *findopen(const char *from, const char *tag) {
	size_t len = strlen(tag);
	for (const char *p = from; (p = strchr(p, '<')) != NULL; p++) {
		if (strncmp(p + 1, tag, len) == 0 && strchr(" >/\n\t\r", p[1 + len]) && p[1 + len]) return p;
	}
	return NULL;
}

// The value of attribute `name` in the start tag at `open`, copied to `out` (at most size - 1 characters).
void attribute(const char *open, const char *name, char *out, size_t size) {
	char key[64];
	snprintf(key, sizeof key, " %s=\"", name);
	const char *end = strchr(open, '>');
	const char *a = strstr(open, key);
	out[0] = 0;
	if (!a || !end || a > end) return;
	a += strlen(key);
	snprintf(out, size, "%.*s", (int)strcspn(a, "\""), a);
}

// The text between the start tag at `open` and the next '<' (the text() of a leaf element; at most size - 1 characters).
void innertext(const char *open, char *out, size_t size) {
	const char *from = strchr(open, '>');
	out[0] = 0;
	if (!from) return;
	from++;
	snprintf(out, size, "%.*s", (int)strcspn(from, "<"), from);
}

int main(void) {
	char *doc = getdoc("rsc/test3.xml");
	if (!doc) {
		printf("Error: rsc/test3.xml not found.\n");
		return 0;
	}
	char upc[64], stock[64], text[256];

	// //item[1]: the first item
	const char *item = findopen(doc, "item");
	if (!item) {
		printf("Error: rsc/test3.xml has no item.\n");
		free(doc);
		return 0;
	}
	attribute(item, "upc", upc, sizeof upc);
	attribute(item, "stock", stock, sizeof stock);
	printf("For the first item :  upc = %s and stock = %s\n", upc, stock);

	// //price/text()
	printf("\nThe prices of each item are : ");
	for (const char *p = findopen(doc, "price"); p; p = findopen(p + 1, "price")) {
		innertext(p, text, sizeof text);
		printf("%s  ", text);
	}
	printf("\n");

	// //name
	printf("\nThe names of each item are as follows :\n");
	for (const char *p = findopen(doc, "name"); p; p = findopen(p + 1, "name")) {
		innertext(p, text, sizeof text);
		printf("  %s\n", text);
	}
	free(doc);
	return 0;
}
