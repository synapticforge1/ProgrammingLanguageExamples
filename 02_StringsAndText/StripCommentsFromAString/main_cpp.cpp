// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (fixed strings instead of standard input). See ATTRIBUTION.md.
#include <iostream>
#include <string>

std::string strip_white(const std::string& input)
{
   size_t b = input.find_first_not_of(' ');
   if (b == std::string::npos) b = 0;
   return input.substr(b, input.find_last_not_of(' ') + 1 - b);
}

std::string strip_comments(const std::string& input, const std::string& delimiters)
{
   return strip_white(input.substr(0, input.find_first_of(delimiters)));
}

int main( ) {
   std::string input("apples ; pears # and bananas");
   std::cout << strip_comments(input, ";#") << std::endl;
   std::cout << strip_comments(input, "!") << std::endl;
   return 0;
}
