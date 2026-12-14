// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#define ARRAY_CONCAT(TYPE, A, An, B, Bn) \
  (TYPE *)array_concat((const void *)(A), (An), (const void *)(B), (Bn), sizeof(TYPE));

void *array_concat(const void *a, size_t an,
                   const void *b, size_t bn, size_t s)
{
  char *p = malloc(s * (an + bn));
  memcpy(p, a, an*s);
  memcpy(p + an*s, b, bn*s);
  return p;
}

static void show(const int *v, size_t n)
{
  printf("[");
  for (size_t i = 0; i < n; i++)
    printf("%s%d", i ? ", " : "", v[i]);
  printf("]");
}

// testing
const int a[] = { 1, 2, 3, 4, 5 };
const int b[] = { 6, 6, 6, 6, 6 };

int main(void)
{
  int *c = ARRAY_CONCAT(int, a, 5, b, 5);

  show(a, 5);
  printf(" ~ ");
  show(b, 5);
  printf(" => ");
  show(c, 10);
  printf("\n");

  free(c);
  return EXIT_SUCCESS;
}
