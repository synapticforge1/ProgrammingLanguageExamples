// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form
let fmt (x: float) =
    Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)

// Brother's formula
let mutable e0 = 0.0
let mutable e = 2.0
let mutable n = 0
let mutable fact = 1.0
while e - e0 > 1e-15 do
    e0 <- e
    n <- n + 1
    fact <- fact * float (2 * n * (2 * n + 1))
    e <- e + (2.0 * float n + 2.0) / fact

printfn "Computed e = %s" (fmt e)
printfn "Real e = %s" (fmt Math.E)
