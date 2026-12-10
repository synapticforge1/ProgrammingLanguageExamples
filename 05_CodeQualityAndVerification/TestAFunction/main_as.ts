// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function isPalindrome(s: string): bool {
  const n = s.length;
  for (let i = 0; i < n / 2; i++) {
    if (s.charCodeAt(i) != s.charCodeAt(n - 1 - i)) return false;
  }
  return true;
}

function test(): void {
  assert(isPalindrome(""));
  assert(isPalindrome("a"));
  assert(isPalindrome("aa"));
  assert(!isPalindrome("baa"));
  assert(isPalindrome("baab"));
  assert(isPalindrome("ba_ab"));
  assert(!isPalindrome("ba_ ab"));
  assert(isPalindrome("ba _ ab"));
  assert(!isPalindrome("abab"));

  const x = "ab".repeat(1 << 15);
  assert(x.length == 65536);
  let reversed = "";
  const chars = new Array<string>(x.length);
  for (let i = 0; i < x.length; i++) chars[x.length - 1 - i] = x.charAt(i);
  reversed = chars.join("");
  const longPalindrome = x + reversed;
  assert(isPalindrome(longPalindrome));
  assert(longPalindrome.length == 131072);

  console.log("All tests passed!");
}

test();
