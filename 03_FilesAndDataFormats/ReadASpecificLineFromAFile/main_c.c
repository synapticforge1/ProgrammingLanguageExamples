/* Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
/* The RC code maps the file with mmap (POSIX only); this version reads it with fopen/fread and keeps the line scan. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Finds line line_no (1-based) of the file; returns the line count seen when it is missing. */
static int read_file_line(const char *path, int line_no, char **line, int *total)
{
	FILE *fp = fopen(path, "rb");
	long size, i, start = -1, end = -1;
	int ln;
	char *buf;

	if (!fp) return -1;
	fseek(fp, 0, SEEK_END);
	size = ftell(fp);
	fseek(fp, 0, SEEK_SET);
	buf = malloc(size + 1);
	size = (long)fread(buf, 1, size, fp);
	fclose(fp);

	if (line_no < 1) { free(buf); return 0; } /* line_no starts at 1 */
	if (line_no == 1) start = 0;
	line_no--; /* back to zero based, easier */

	for (i = ln = 0; i < size && ln <= line_no; i++) {
		if (buf[i] != '\n') continue;
		if (++ln == line_no) start = i + 1;
		else if (ln == line_no + 1) end = i;
	}
	*total = ln + (size > 0 && buf[size - 1] != '\n');
	if (start < 0 || start >= size) { free(buf); return 0; }
	if (end < 0) end = size;
	*line = malloc(end - start + 1);
	memcpy(*line, buf + start, end - start);
	(*line)[end - start] = 0;
	free(buf);
	return 1;
}

int main(void)
{
	char *line = NULL;
	int total = 0;
	int r = read_file_line("rsc/input.txt", 7, &line, &total);
	if (r < 0) {
		puts("File 'input.txt' not found.");
	} else if (r == 0) {
		printf("There are only %d lines in the file\n", total);
	} else {
		/* trim the line */
		char *s = line;
		size_t n;
		while (*s == ' ' || *s == '\t' || *s == '\r') s++;
		n = strlen(s);
		while (n > 0 && (s[n - 1] == ' ' || s[n - 1] == '\t' || s[n - 1] == '\r')) s[--n] = 0;
		if (n == 0) puts("The seventh line is empty");
		else printf("The seventh line is : %s\n", s);
		free(line);
	}
	return 0;
}
