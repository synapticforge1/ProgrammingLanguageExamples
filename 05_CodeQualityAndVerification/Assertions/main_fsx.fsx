// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# assert is checked when DEBUG is defined, which fsi does by default.
let x = 42
assert (x = 42)
printfn "Assertion passed: the value is 42"
// assert (x = 5)  -> fails the assertion and stops the program
