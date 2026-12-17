// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

int main()
{
	char *object = 0;

	if (object == NULL) {
		puts("x is None");
	}
	return 0;
}
