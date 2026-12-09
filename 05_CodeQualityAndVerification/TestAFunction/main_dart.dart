// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14). Dart's assert is skipped under plain dart run, so check() throws instead.
bool isPalindrome(String s) => s == s.split('').reversed.join();

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main() {
  const testCases = [
    ('', true), ('a', true), ('aa', true), ('baa', false), ('baab', true),
    ('ba_ab', true), ('ba_ ab', false), ('ba _ ab', true), ('abab', false),
  ];
  for (final (inputStr, expected) in testCases) {
    final result = isPalindrome(inputStr);
    check(result == expected, "isPalindrome('$inputStr') returned $result, expected $expected");
  }

  final x = 'ab' * (1 << 15);
  check(x.length == 65536, 'Length of x is ${x.length}, expected 65536');
  final xReversed = x.split('').reversed.join();
  final longPalindrome = x + xReversed;
  check(isPalindrome(longPalindrome), 'isPalindrome failed for long palindrome of length ${longPalindrome.length}');
  check(longPalindrome.length == 131072, 'Length of long palindrome is ${longPalindrome.length}, expected 131072');

  print('All tests passed!');
}
