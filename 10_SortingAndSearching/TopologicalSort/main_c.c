// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strtok_r is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

char input[2048];

typedef struct item_t item_t, *item;
struct item_t { const char *name; int *deps, n_deps, idx, depth; };

int get_item(item *list, int *len, const char *name)
{
	int i;
	item lst = *list;

	for (i = 0; i < *len; i++)
		if (!strcmp(lst[i].name, name)) return i;

	lst = *list = realloc(lst, ++*len * sizeof(item_t));
	i = *len - 1;
	memset(lst + i, 0, sizeof(item_t));
	lst[i].idx = i;
	lst[i].name = name;
	return i;
}

void add_dep(item it, int i)
{
	if (it->idx == i) return;
	it->deps = realloc(it->deps, (it->n_deps + 1) * sizeof(int));
	it->deps[it->n_deps++] = i;
}

int parse_input(item *ret)
{
	int n_items = 0;
	int i, parent, idx;
	item list = 0;

	char *s, *e, *word, *we;
	for (s = input; ; s = 0) {
		if (!(s = strtok_r(s, "\n", &e))) break;

		for (i = 0, word = s; ; i++, word = 0) {
			if (!(word = strtok_r(word, " \t", &we))) break;
			idx = get_item(&list, &n_items, word);

			if (!i) parent = idx;
			else    add_dep(list + parent, idx);
		}
	}

	*ret = list;
	return n_items;
}

/* recursively resolve compile order; negative means loop */
int get_depth(item list, int idx, int bad)
{
	int max, i, t;

	if (!list[idx].deps)
		return list[idx].depth = 1;

	if ((t = list[idx].depth) < 0) return t;

	list[idx].depth = bad;
	for (max = i = 0; i < list[idx].n_deps; i++) {
		if ((t = get_depth(list, list[idx].deps[i], bad)) < 0) {
			max = t;
			break;
		}
		if (max < t + 1) max = t + 1;
	}
	return list[idx].depth = max;
}

static int cmp_item(const void *a, const void *b)
{
	return strcmp((*(const item_t **)a)->name, (*(const item_t **)b)->name);
}

/* returns 1 when orderable; prints the compile order (one level per line) when show is set */
int run(const char *dw01_extra, int show)
{
	int i, j, n, bad = -1, max, min, ok = 1;
	item items;
	snprintf(input, sizeof input,
		"des_system_lib   std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee\n"
		"dw01             ieee dw01 dware gtech %s\n"
		"dw02             ieee dw02 dware\n"
		"dw03             std synopsys dware dw03 dw02 dw01 ieee gtech\n"
		"dw04             dw04 ieee dw01 dware gtech\n"
		"dw05             dw05 ieee dware\n"
		"dw06             dw06 ieee dware\n"
		"dw07             ieee dware\n"
		"dware            ieee dware\n"
		"gtech            ieee gtech\n"
		"ramlib           std ieee\n"
		"std_cell_lib     ieee std_cell_lib\n"
		"synopsys\n", dw01_extra);
	n = parse_input(&items);

	for (i = 0; i < n; i++)
		if (!items[i].depth && get_depth(items, i, bad) < 0) bad--;

	for (i = 0, max = min = 0; i < n; i++) {
		if (items[i].depth > max) max = items[i].depth;
		if (items[i].depth < min) min = items[i].depth;
	}
	if (min < 0) ok = 0;

	if (show) {
		for (i = min; i <= max; i++) {
			const item_t *lvl[64];
			int cnt = 0;
			if (!i) continue;

			if (i < 0) printf("   [unorderable]");
			else	   printf("%d:", i);

			for (j = 0; j < n; j++)
				if (items[j].depth == i) lvl[cnt++] = &items[j];
			qsort(lvl, cnt, sizeof *lvl, cmp_item);
			for (j = 0; j < cnt; j++)
				printf(" %s", lvl[j]->name);
			putchar('\n');
		}
	}
	return ok;
}

int main()
{
	printf("Compile order, one dependency level per line:\n");
	run("", 1);
	printf("\nWith dw04 added to the dependencies of dw01:\n");
	puts(run("dw04", 0) ? "orderable" : "unorderable: dependency cycle detected");
	return 0;
}
