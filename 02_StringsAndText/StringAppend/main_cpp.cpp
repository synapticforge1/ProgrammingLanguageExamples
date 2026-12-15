// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

int main() {
   std::string str("12345678");
   str.append("9!");
   std::cout << str << std::endl;
   return 0;
}
