// Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string>
#include <iostream>

int main() {
   std::string s = "hello";
   std::cout << s << " world" << std::endl;
   std::string s2 = s + " world";
   std::cout << s2 << std::endl;
   return 0;
}
