// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Adapted from the Rosetta Code C solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
#include <stdio.h>

int main()
{
	int i;
	printf("\033[?1049h\033[H\n");
	printf("Alternate buffer!\n");
	for (i = 5; i; i--) {
		printf("Going back in: %d\n", i);
	}
	printf("\033[?1049l\n");

	return 0;
}
