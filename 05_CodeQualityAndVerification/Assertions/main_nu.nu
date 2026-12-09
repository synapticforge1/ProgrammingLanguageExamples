# Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std/assert

let x = 42
assert ($x == 42)
print "Assertion passed: the value is 42"
# assert ($x == 5)  -> "Assertion failed" error, the script stops
