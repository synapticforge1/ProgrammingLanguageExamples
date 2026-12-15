// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

int main()
{
  std::string s = "abcdefgh";

  int const n = 2;
  int const m = 3;
  char const c = 'd';
  std::string const sub = "cd";

  std::cout << s.substr(n-1, m)<< "\n";
  std::cout << s.substr(n-1) << "\n";
  std::cout << s.substr(0, s.size()-1) << "\n";
  std::cout << s.substr(s.find(c), m) << "\n";
  std::cout << s.substr(s.find(sub), m) << "\n";
}
