// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <cctype>
#include <iostream>
#include <string>

/// \brief in-place convert string to upper case
void str_toupper(std::string &str) {
  std::transform(str.begin(),
                 str.end(),
                 str.begin(),
                 (int(*)(int)) std::toupper);
}

/// \brief in-place convert string to lower case
void str_tolower(std::string &str) {
  std::transform(str.begin(),
                 str.end(),
                 str.begin(),
                 (int(*)(int)) std::tolower);
}

/// \brief in-place swap the case of every letter
void str_swapcase(std::string &str) {
  for (char &c : str)
    c = std::isupper((unsigned char)c) ? std::tolower((unsigned char)c) : std::toupper((unsigned char)c);
}

/// \brief first letter upper, the rest lower
void str_capitalize(std::string &str) {
  str_tolower(str);
  if (!str.empty()) str[0] = std::toupper((unsigned char)str[0]);
}

/// \brief like Python's str.title(): a letter after a non-letter starts a word
void str_title(std::string &str) {
  bool prev_alpha = false;
  for (char &c : str) {
    bool a = std::isalpha((unsigned char)c);
    if (a) c = prev_alpha ? std::tolower((unsigned char)c) : std::toupper((unsigned char)c);
    prev_alpha = a;
  }
}

/// \brief like Python's string.capwords(): capitalize each space-separated word
void str_capwords(std::string &str) {
  bool start = true;
  for (char &c : str) {
    if (c == ' ') start = true;
    else if (start) { c = std::toupper((unsigned char)c); start = false; }
    else c = std::tolower((unsigned char)c);
  }
}

int main() {
  std::string foo("alphaBETA");
  str_toupper(foo);
  std::cout << foo << std::endl;
  foo = "alphaBETA";
  str_tolower(foo);
  std::cout << foo << std::endl;
  foo = "alphaBETA";
  str_swapcase(foo);
  std::cout << foo << std::endl;
  foo = "fOo bAR";
  str_capitalize(foo);
  std::cout << foo << std::endl;
  foo = "fOo bAR";
  str_title(foo);
  std::cout << foo << std::endl;
  foo = "fOo bAR";
  str_capwords(foo);
  std::cout << foo << std::endl;
  foo = "foo's bar";
  str_title(foo);
  std::cout << foo << std::endl;
  foo = "foo's bar";
  str_capwords(foo);
  std::cout << foo << std::endl;
  return 0;
}
