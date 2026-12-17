// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// C has no nested functions (the RC code uses a GCC extension that Clang, used by zig cc, lacks), so the inner
// function is a file-level function that receives the outer function's variables by pointer.
#include <stdlib.h>
#include <stdio.h>

typedef struct {
	char str[30];
} item;

static item makeItem(int *counter, const char *separator) {
	item holder;
	char names[5][10] = {"first", "second", "third", "fourth", "fifth"};

	sprintf(holder.str, "%d%s%s", *counter + 1, separator, names[*counter]);
	++*counter;

	return holder;
}

item* makeList(char* separator) {
	int counter = 0, i;
	item* list = (item*)malloc(3 * sizeof(item));

	for (i = 0; i < 3; i++)
		list[i] = makeItem(&counter, separator);

	return list;
}

int main() {
	int i;
	item* list = makeList(". ");

	for (i = 0; i < 3; i++)
		printf("%s\n", list[i].str);

	free(list);
	return 0;
}
