// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

#define SWAP(r,s)  do{ t=r; r=s; s=t; } while(0)

void StoogeSort(int a[], int i, int j) 
{
   int t;
   
   if (a[j] < a[i]) SWAP(a[i], a[j]);
   if (j - i > 1)
   {
       t = (j - i + 1) / 3;
       StoogeSort(a, i, j - t);
       StoogeSort(a, i + t, j);
       StoogeSort(a, i, j - t);
   }
}

static void show(const int *a, int n)
{
   for (int i = 0; i < n; i++)
      printf("%s%d", i ? " " : "", a[i]);
   printf("\n");
}
  
int main(int argc, char *argv[])
{
   int nums[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
   int n;
  
   n = sizeof(nums)/sizeof(int);
   show(nums, n);
   StoogeSort(nums, 0, n-1);
   show(nums, n);
   
   return 0;
}
