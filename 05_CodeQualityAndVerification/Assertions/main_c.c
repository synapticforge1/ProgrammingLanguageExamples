// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <assert.h>
#include <stdio.h>

int main(){
   int a = 42;
   assert(a == 42); /* aborts program when a is not 42, unless the NDEBUG macro was defined */
   printf("Assertion passed: the value is 42\n");

   return 0;
}
