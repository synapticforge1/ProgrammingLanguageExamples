// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each value is printed with the "G14" format (D74): 14 significant digits.
open System

let g14 (x: float) = x.ToString("G14", Globalization.CultureInfo.InvariantCulture)

let rad = Math.PI / 4.0
let deg = 45.0
printfn "Sine: %s %s" (g14 (Math.Sin rad)) (g14 (Math.Sin(deg * Math.PI / 180.0)))
printfn "Cosine: %s %s" (g14 (Math.Cos rad)) (g14 (Math.Cos(deg * Math.PI / 180.0)))
printfn "Tangent: %s %s" (g14 (Math.Tan rad)) (g14 (Math.Tan(deg * Math.PI / 180.0)))
let arcsine = Math.Asin(Math.Sin rad)
printfn "Arcsine: %s %s" (g14 arcsine) (g14 (arcsine * 180.0 / Math.PI))
let arccosine = Math.Acos(Math.Cos rad)
printfn "Arccosine: %s %s" (g14 arccosine) (g14 (arccosine * 180.0 / Math.PI))
let arctangent = Math.Atan(Math.Tan rad)
printfn "Arctangent: %s %s" (g14 arctangent) (g14 (arctangent * 180.0 / Math.PI))
