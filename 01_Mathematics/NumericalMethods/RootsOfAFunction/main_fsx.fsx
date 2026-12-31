// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Globalization

// The "e6" format would write a three-digit exponent (e-016), so the format is spelled out.
let exp (x: float) = x.ToString("0.000000e+00", CultureInfo.InvariantCulture)

let f x = x * x * x - 3.0 * x * x + 2.0 * x

let step = 0.001 // Smaller step values produce more accurate and precise results
let start = -1.0
let stop = 3.0

let rec scan x sign =
    if x <= stop then
        let value = f x
        if value = 0.0 then
            // We hit a root
            printfn "Root found at %s" (exp x)
        elif (value > 0.0) <> sign then
            // We passed a root
            printfn "Root found near %s" (exp x)
        scan (x + step) (value > 0.0)

scan start (f start > 0.0)
