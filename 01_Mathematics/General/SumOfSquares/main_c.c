/* Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
#include <stdio.h>

double squaredsum(double *l, int e)
{
   int i; double sum = 0.0;
   for(i = 0 ; i < e ; i++) sum += l[i]*l[i];
   return sum;
}

int main()
{
   double list[5] = {1.0, 2.0, 3.0, 4.0, 5.0};

   printf("%.0f\n", squaredsum(list, 5));
   printf("%.0f\n", squaredsum(list, 5));
   printf("%.0f\n", squaredsum(list, 5));
   /* the same without using a real list as if it were 0-element long */
   printf("%.0f\n", squaredsum(NULL, 0));
   return 0;
}
