// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A stateful class that takes one number at a time.
open System
open System.Globalization

type SD() =
    let mutable sum = 0.0
    let mutable sum2 = 0.0
    let mutable n = 0.0

    member _.Calculate(x: float) =
        sum <- sum + x
        sum2 <- sum2 + x * x
        n <- n + 1.0
        sqrt (sum2 / n - (sum * sum) / (n * n))

// 14 significant digits (D74; "E13" has 13 after the point), read back for the shortest form, ".0" on a whole number.
// The invariant culture keeps the decimal point on systems whose language uses a comma.
let fmt (x: float) =
    let inv = CultureInfo.InvariantCulture
    let s = Double.Parse(x.ToString("E13", inv), inv).ToString("R", inv)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let sd = SD()
for value in [ 2; 4; 4; 4; 5; 5; 7; 9 ] do
    let result = sd.Calculate(float value)
    printfn "%d, %s" value (fmt result)
