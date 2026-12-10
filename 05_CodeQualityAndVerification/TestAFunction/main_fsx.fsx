// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let isPalindrome (s: string) : bool =
    let n = s.Length
    let mutable ok = true
    for i in 0 .. n / 2 - 1 do
        if s.[i] <> s.[n - 1 - i] then ok <- false
    ok

let testCases =
    [ "", true
      "a", true
      "aa", true
      "baa", false
      "baab", true
      "ba_ab", true
      "ba_ ab", false
      "ba _ ab", true
      "abab", false ]

for (input, expected) in testCases do
    let result = isPalindrome input
    assert (result = expected)
    if result <> expected then failwithf "isPalindrome('%s') returned %b, expected %b" input result expected

let x = String.replicate (1 <<< 15) "ab"
assert (x.Length = 65536)
let reversed = System.String(Array.rev (x.ToCharArray()))
let longPalindrome = x + reversed
assert (isPalindrome longPalindrome)
assert (longPalindrome.Length = 131072)
if not (isPalindrome longPalindrome) || longPalindrome.Length <> 131072 then failwith "long palindrome test failed"

printfn "All tests passed!"
