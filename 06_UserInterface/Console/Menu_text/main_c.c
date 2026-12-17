// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

const char *menu_select(const char *const *items, const char *prompt);

int
main(void)
{
	const char *items[] = {"fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit", NULL};
	const char *prompt = "Enter your choice";

	for (;;) {
		const char *choice = menu_select(items, prompt);
		if (choice == NULL)
			break;
		if (strcmp(choice, "Exit") == 0) {
			printf("\nGoodbye!\n");
			break;
		}
		printf("\nYou chose : %s\n", choice);
	}

	return EXIT_SUCCESS;
}

const char *
menu_select(const char *const *items, const char *prompt)
{
	char buf[BUFSIZ];
	int i;
	int choice = 0;
	int choice_max;

	if (items == NULL)
		return NULL;

	do {
		printf("\n   M E N U\n\n");
		for (i = 0; items[i] != NULL; i++) {
			printf("%d: %s\n", i + 1, items[i]);
		}
		choice_max = i;
		printf("\n%s 1 - %d : ", prompt, choice_max);
		if (fgets(buf, sizeof(buf), stdin) != NULL) {
			choice = atoi(buf);
		} else {
			return NULL;
		}
	} while (1 > choice || choice > choice_max);

	return items[choice - 1];
}
