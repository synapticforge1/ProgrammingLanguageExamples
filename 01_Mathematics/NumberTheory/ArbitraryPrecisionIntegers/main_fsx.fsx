// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
let answer = 5I ** (int (4I ** (int (3I ** 2))))
let sans = answer.ToString()
printfn "5**4**3**2 = %s...%s and has %d digits" (sans.Substring(0, 20)) (sans.Substring(sans.Length - 20)) sans.Length
