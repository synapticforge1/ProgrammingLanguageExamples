// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <cassert> // assert.h also works
#include <iostream>

int main()
{
  int a = 42;

  assert(a == 42); // Aborts program if a is not 42, unless the NDEBUG macro was defined
                    // when including <cassert>, in which case it has no effect
  std::cout << "Assertion passed: the value is 42\n";
}
