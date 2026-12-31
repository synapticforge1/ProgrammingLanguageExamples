// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Transliterated from main_ts.ts (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let rec toFraction (x: float) : string =
    if x < 0.0 then
        "-" + toFraction (-x)
    else
        let tolerance = 0.0
        let mutable h1 = 1.0
        let mutable h2 = 0.0
        let mutable k1 = 0.0
        let mutable k2 = 1.0
        let mutable b = x
        let mutable go = true
        while go do
            let a = floor b
            let mutable aux = h1
            h1 <- a * h1 + h2
            h2 <- aux
            aux <- k1
            k1 <- a * k1 + k2
            k2 <- aux
            b <- 1.0 / (b - a)
            go <- abs (x - h1 / k1) > x * tolerance
        sprintf "%d/%d" (int64 (Math.Round h1)) (int64 (Math.Round k1))

for d in [ 0.9054054; 0.518518; 0.75 ] do
    printfn "%s %s" (d.ToString("R", CultureInfo.InvariantCulture)) (toFraction d)
for s in "0.9054054 0.518518 0.75".Split(' ') do
    printfn "%s %s" s (toFraction (Double.Parse(s, CultureInfo.InvariantCulture)))
