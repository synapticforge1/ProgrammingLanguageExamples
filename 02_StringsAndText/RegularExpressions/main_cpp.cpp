// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <iterator>
#include <regex>

int main()
{
  std::regex re(".* string$");
  std::string s = "This is a string";

  // match the complete string
  if (std::regex_match(s, re))
    std::cout << "Ends with string.\n";

  // replace a substring
  std::regex re2(" a ");
  std::string dest_string;
  std::regex_replace(std::back_inserter(dest_string),
                     s.begin(), s.end(),
                     re2,
                     " another ");
  std::cout << dest_string << std::endl;
}
