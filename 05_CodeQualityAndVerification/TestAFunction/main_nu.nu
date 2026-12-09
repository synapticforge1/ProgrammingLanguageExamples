# Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14).
use std/assert

def is_palindrome [s: string] {
    $s == ($s | str reverse)
}

let test_cases = [
    ["" true] ["a" true] ["aa" true] ["baa" false] ["baab" true]
    ["ba_ab" true] ["ba_ ab" false] ["ba _ ab" true] ["abab" false]
]
for tc in $test_cases {
    let result = (is_palindrome $tc.0)
    assert ($result == $tc.1) $"is_palindrome\('($tc.0)'\) returned ($result), expected ($tc.1)"
}

let x = (1..(2 ** 15) | each { "ab" } | str join)
assert (($x | str length) == 65536)
let long_palindrome = $x + ($x | str reverse)
assert (is_palindrome $long_palindrome)
assert (($long_palindrome | str length) == 131072)

print "All tests passed!"
