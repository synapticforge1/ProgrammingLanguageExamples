// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated to print no uninitialised memory (its output is nondeterministic): it keeps the malloc'd pointer, and NULL marks "undefined". See ATTRIBUTION.md.
// C has no undefined-value test: reading an uninitialised int or malloc'd memory is undefined behaviour,
// so a pointer is used and NULL is the only state the program can test.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void check(const void *name, const char *which)
{
  if (name == NULL)
    printf("name is undefined at %s check\n", which);
}

int main(void)
{
  void *name = NULL;
  check(name, "first");

  name = malloc(10);
  if (name) strcpy(name, "Chocolate");
  check(name, "second");

  free(name);
  name = NULL;
  check(name, "third");

  name = malloc(sizeof(int));
  if (name) *(int *)name = 42;
  check(name, "fourth");
  free(name);

  puts("Done");
  return 0;
}
