// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <new>

int main()
{
  const int n = 10;
  int* p = new int[n];            // allocate an array of 10 ints
  int sum = 0;
  for (int i = 0; i < n; i++) { p[i] = i*i; sum += p[i]; }
  std::cout << "heap: " << n << " ints filled with i*i, sum = " << sum << "\n";

  int* q = new int[n+1];          // "grow": allocate a larger block, copy, release the old one
  for (int i = 0; i < n; i++) q[i] = p[i];
  delete[] p;                     // deallocation of arrays must use delete[]
  p = q;
  p[n] = 100;
  sum = 0;
  for (int i = 0; i < n+1; i++) sum += p[i];
  std::cout << "heap: grown to " << n+1 << " ints, last = " << p[n] << ", sum = " << sum << "\n";

  int* z = new int[n]();          // value-initialized: all zeros
  sum = 0;
  for (int i = 0; i < n; i++) sum += z[i];
  std::cout << "heap: zeroed " << n << " ints, sum = " << sum << "\n";

  {
    int onstack[n];               // stack: released when the block ends
    sum = 0;
    for (int i = 0; i < n; i++) { onstack[i] = i*3; sum += onstack[i]; }
    std::cout << "stack: " << n << " ints filled with i*3, sum = " << sum << "\n";
  }

  delete[] p;
  delete[] z;
  std::cout << "released\n";
}
