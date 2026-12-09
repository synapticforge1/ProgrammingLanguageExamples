// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

int main()
{
  /* strings: the pairwise-swap loop of the first RC program, comparing whole strings */
  const char *v[3] = { "lions, tigers, and", "bears, oh my!", "(from the \"Wizard of OZ\")" };
  const char *tempStr;
  int i, j;

  printf("Before: x = %s; y = %s; z = %s\n", v[0], v[1], v[2]);
  for (i = 0; i < 2; i++) {
    for (j = i + 1; j < 3; j++) {
      if (strcmp(v[i], v[j]) > 0) {
        tempStr = v[j];
        v[j] = v[i];
        v[i] = tempStr;
      }
    }
  }
  printf("After:  x = %s; y = %s; z = %s\n", v[0], v[1], v[2]);

  /* integers: the second RC program */
  int x = 77444,y=-12,z=0,temp;

  printf("Before: x = %d; y = %d; z = %d\n", x, y, z);

  do{
  temp = x;

  if(temp > y){
    x = y;
    y = temp;
  }

  if(z < y){
    temp = y;
    y = z;
    z = temp;
  }
  }while(x>y || y>z);

  printf("After:  x = %d; y = %d; z = %d\n", x, y, z);

  return 0;
}
