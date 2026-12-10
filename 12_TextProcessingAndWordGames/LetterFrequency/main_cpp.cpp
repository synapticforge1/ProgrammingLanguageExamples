// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <cctype>
#include <cstdint>
#include <fstream>
#include <iostream>

int main()
{
  std::ifstream input("rsc/unixdict.txt", std::ios_base::binary);
  if (!input)
  {
    std::cerr << "error: can't open file\n";
    return -1;
  }

  size_t count[256];
  std::fill_n(count, 256, 0);

  for (char c; input.get(c); ++count[uint8_t(c)]) // process input file
    ; // empty loop body

  for (size_t i = 'a'; i <= 'z'; ++i)
  {
    // letters only, upper and lower case counted together
    std::cout << char(i) << "=" << count[i] + count[std::toupper(int(i))] << '\n';
  }
}
