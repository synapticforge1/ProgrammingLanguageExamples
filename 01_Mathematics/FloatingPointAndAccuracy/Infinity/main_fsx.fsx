// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let show (x: float) =
    printfn "%s" (if System.Double.IsInfinity x then "true" else "false")
    printfn "%s" (if System.Double.IsFinite x then "true" else "false")
    printfn "%s %s" (if x < 0.0 then "true" else "false") (if x > 0.0 then "true" else "false")

let p = System.Double.PositiveInfinity // +∞
show p
show -p // -∞
