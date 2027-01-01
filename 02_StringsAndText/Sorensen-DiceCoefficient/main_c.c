// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changes: reads rsc/tasklist_sorenson.txt, counts a one-letter word as one token (as main_py does), and ranks every
// task with qsort (value descending, ties by task text descending). Bigrams are bytes, as in the RC code.
// Changed (D99): a task list with fewer than five lines prints the lines it has (it read past the end of the results).
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef char bigram[2];

static inline int cmp_bigrams(const void * a_, const void * b_) {
	const bigram * a = a_, * b = b_;
	int res = (*a)[0] - (*b)[0];
	return res ? res : (*a)[1] - (*b)[1];
}

bigram * bigrams(const size_t len, const char s[len], size_t * size) {
	size_t n_bigrams = 0;
	bigram * set = calloc(len + 1, sizeof *set); // Maximum bigrams assuming S is one word
	if (!set) return NULL;

	// Seek to beginning of next word until string runs out
	while (*(s += strspn(s, " "))) {
		char c = tolower((unsigned char)*s); // First character of bi-gram
		if (!s[1] || s[1] == ' ') {
			// A one-letter word is a single token
			set[n_bigrams][0] = c;
			set[n_bigrams++][1] = '\0';
		}
		while (*++s && *s != ' ') {
			// Confirmed there is a second character, so add bi-gram
			set[n_bigrams][0] = c;
			// The second character becomes the first in the next bi-gram of the word
			set[n_bigrams++][1] = c = tolower((unsigned char)*s);
		}
	}

	*size = n_bigrams;
	qsort(set, n_bigrams, sizeof *set, cmp_bigrams);
	return set;
}

double sørensen_dice(size_t len1, size_t len2, const bigram bigrams1[len1], const bigram bigrams2[len2]) {
	size_t intersect = 0, i = 0, j = 0;
	while (i < len1 && j < len2) {
		int cmp = cmp_bigrams(bigrams1 + i, bigrams2 + j);
		if (cmp == 0) intersect++;
		if (cmp <= 0) i++;
		if (cmp >= 0) j++;
	}
	return 2. * intersect / (len1 + len2);
}

struct result {
	double coefficient;
	const char * line;
};

static int cmp_results(const void * a_, const void * b_) {
	const struct result * a = a_, * b = b_;
	if (a->coefficient != b->coefficient) return a->coefficient < b->coefficient ? 1 : -1;
	return strcmp(b->line, a->line);
}

int main(void) {
	FILE * fd = fopen("rsc/tasklist_sorenson.txt", "rb");
	if (!fd) return 1;
	size_t n_lines = 0, cap = 2048;
	char ** lines = malloc(cap * sizeof *lines);
	char buf[4096];
	while (fgets(buf, sizeof buf, fd)) {
		size_t n = strlen(buf);
		while (n && (buf[n - 1] == '\n' || buf[n - 1] == '\r')) buf[--n] = '\0';
		if (n_lines == cap) lines = realloc(lines, (cap *= 2) * sizeof *lines);
		lines[n_lines++] = strdup(buf);
	}
	fclose(fd);

	bigram ** task_bigrams = malloc(n_lines * sizeof *task_bigrams);
	size_t * task_sizes = malloc(n_lines * sizeof *task_sizes);
	for (size_t i = 0; i < n_lines; i++)
		task_bigrams[i] = bigrams(strlen(lines[i]), lines[i], &task_sizes[i]);

	const char * tests[] = {"Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"};
	struct result * results = malloc(n_lines * sizeof *results);
	for (int t = 0; t < 4; t++) {
		size_t sbgs_len = 0;
		bigram * search_bigrams = bigrams(strlen(tests[t]), tests[t], &sbgs_len);
		for (size_t i = 0; i < n_lines; i++) {
			results[i].coefficient = sørensen_dice(sbgs_len, task_sizes[i], search_bigrams, task_bigrams[i]);
			results[i].line = lines[i];
		}
		qsort(results, n_lines, sizeof *results, cmp_results);
		printf("\n%s:\n", tests[t]);
		for (size_t i = 0; i < 5 && i < n_lines; i++)
			printf("  %.6f  %s\n", results[i].coefficient, results[i].line);
		free(search_bigrams);
	}
	return 0;
}
