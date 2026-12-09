// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14). The RC page's static_assert tests run at compile time; the long strings are checked at run time.
#include <algorithm>
#include <cassert>
#include <iostream>
#include <string>
#include <string_view>

constexpr bool is_palindrome(std::string_view s)
{
  return std::equal(s.begin(), s.begin()+s.length()/2, s.rbegin());
}

void CompileTimeTests()
{
  static_assert(is_palindrome(""));
  static_assert(is_palindrome("a"));
  static_assert(is_palindrome("aa"));
  static_assert(!is_palindrome("baa"));
  static_assert(is_palindrome("baab"));
  static_assert(is_palindrome("ba_ab"));
  static_assert(!is_palindrome("ba_ ab"));
  static_assert(is_palindrome("ba _ ab"));
  static_assert(!is_palindrome("abab"));
}

int main()
{
  CompileTimeTests();

  std::string x;
  for (int i = 0; i < (1 << 15); i++) x += "ab";
  assert(x.length() == 65536);
  std::string long_palindrome = x + std::string(x.rbegin(), x.rend());
  assert(is_palindrome(long_palindrome));
  assert(long_palindrome.length() == 131072);

  std::cout << "All tests passed!\n";
}
