// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let addsub x y = (x + y, x - y)

let sum, difference = addsub 33 12
printfn "33 + 12 = %d" sum
printfn "33 - 12 = %d" difference
