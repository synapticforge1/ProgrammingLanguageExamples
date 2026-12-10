// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

typedef struct { const char *s; int ln; } rec_t;

/* sort by datestamp, then by line number, so duplicates come out in file order */
int cmp_rec(const void *aa, const void *bb)
{
	const rec_t *a = aa, *b = bb;
	int c = strncmp(a->s, b->s, 10);
	return c ? c : a->ln - b->ln;
}

int read_file(const char *fn)
{
	FILE *f = fopen(fn, "rb");
	if (!f) return 0;

	fseek(f, 0, SEEK_END);
	long size = ftell(f);
	fseek(f, 0, SEEK_SET);
	char *txt = malloc(size + 2);
	size = (long)fread(txt, 1, size, f);
	fclose(f);
	if (size && txt[size - 1] != '\n') txt[size++] = '\n';
	txt[size] = '\0';

	int i, j, lines = 0, k, count = 0, invalid = 0, all_good = 0;
	for (i = 0; i < size; i++)
		if (txt[i] == '\n') {
			txt[i] = '\0';
			lines++;
		}

	rec_t *rec = calloc(sizeof(rec_t), lines);
	int nrec = 0;
	const char *ptr = txt;
	char *end;
	for (i = 0; i < lines; i++) {
		const char *line = ptr;
		ptr += strlen(line) + 1;
		count++;
		/* 49 whitespace separated fields: the datestamp, then 24 value/flag pairs */
		const char *p = line;
		int nf = 0, good = 0;
		while (*p) {
			while (*p == ' ' || *p == '\t' || *p == '\r') p++;
			if (!*p) break;
			const char *q = p;
			while (*q && *q != ' ' && *q != '\t' && *q != '\r') q++;
			if (nf >= 2 && nf % 2 == 0 && strtol(p, &end, 10) >= 1) good++;
			nf++;
			p = q;
		}
		if (nf != 49) {
			invalid++;
			continue;
		}
		if (good == 24) all_good++;
		const char *d = line;
		while (*d == ' ' || *d == '\t') d++;
		rec[nrec].s = d;
		rec[nrec].ln = i;
		nrec++;
	}

	printf("File = %s\n\nDuplicated dates:\n", fn);
	qsort(rec, nrec, sizeof(rec_t), cmp_rec);
	for (i = 0; i < nrec; i = j) {
		for (j = i + 1; j < nrec && !strncmp(rec[i].s, rec[j].s, 10); j++);
		k = j - i;
		if (k > 1) printf("  %.10s (%d times)\n", rec[i].s, k);
	}

	printf("\nTotal number of records   : %d\n", count);
	printf("Number of invalid records : %d (%.2f%%)\n", invalid, (double)invalid / count * 100.0);
	printf("Number which are all good : %d (%.2f%%)\n", all_good, (double)all_good / count * 100.0);

	free(rec);
	free(txt);
	return 0;
}

int main()
{
	read_file("rsc/readings.txt");
	return 0;
}
