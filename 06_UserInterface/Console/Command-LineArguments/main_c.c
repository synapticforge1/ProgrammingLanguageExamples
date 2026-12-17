// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdlib.h>
#include <stdio.h>

int main(int argc, char* argv[])
{
  int i;
  for (i = 1; i < argc; ++i)
    (void) printf("argument #%d is %s\n", i - 1, argv[i]);
  return EXIT_SUCCESS;
}
