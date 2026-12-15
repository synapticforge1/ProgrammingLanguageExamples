// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

/* size of "members", in bytes */
#define SIZEOF_MEMB (sizeof(int))
#define NMEMB 10

int main(void)
{
  int *ints = malloc(SIZEOF_MEMB*NMEMB);
  int sum = 0;
  for (int i = 0; i < NMEMB; i++) { ints[i] = i*i; sum += ints[i]; }
  printf("heap: %d ints filled with i*i, sum = %d\n", NMEMB, sum);

  /* realloc can be used to increase or decrease an already allocated memory */
  ints = realloc(ints, sizeof(int)*(NMEMB+1));
  ints[NMEMB] = 100;
  sum = 0;
  for (int i = 0; i < NMEMB+1; i++) sum += ints[i];
  printf("heap: grown to %d ints, last = %d, sum = %d\n", NMEMB+1, ints[NMEMB], sum);

  /* calloc sets the memory to 0s */
  int *int2 = calloc(NMEMB, SIZEOF_MEMB);
  sum = 0;
  for (int i = 0; i < NMEMB; i++) sum += int2[i];
  printf("heap: zeroed %d ints, sum = %d\n", NMEMB, sum);

  /* stack: freed automatically when the block ends */
  {
    int onstack[NMEMB];
    sum = 0;
    for (int i = 0; i < NMEMB; i++) { onstack[i] = i*3; sum += onstack[i]; }
    printf("stack: %d ints filled with i*3, sum = %d\n", NMEMB, sum);
  }

  /* all use the same free */
  free(ints); free(int2);
  printf("released\n");
  return 0;
}
