// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code Odin solution (GFDL 1.3), updated to run as one program with plain asserts instead of core:testing and odin test, using main_py.py's test data. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

is_palindrome :: proc(s: string) -> bool {
  return s == strings.reverse(s)
}

main :: proc() {
  palindromes := []string{"", "a", "aa", "baab", "ba_ab", "ba _ ab"}
  for i in palindromes {
    assert(is_palindrome(i), "is_palindrome returned false on a palindrome")
  }

  non_palindromes := []string{"baa", "ba_ ab", "abab"}
  for i in non_palindromes {
    assert(!is_palindrome(i), "is_palindrome returned true on a non-palindrome")
  }

  x := strings.repeat("ab", 1 << 15)
  assert(len(x) == 65536)
  long_palindrome := strings.concatenate({x, strings.reverse(x)})
  assert(is_palindrome(long_palindrome))
  assert(len(long_palindrome) == 131072)

  fmt.println("All tests passed!")
}
