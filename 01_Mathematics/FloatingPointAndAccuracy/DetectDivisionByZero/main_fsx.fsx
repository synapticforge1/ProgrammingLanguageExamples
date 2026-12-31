// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let divCheck (x: int) (y: int) : string =
    try
        let _ = x / y
        let s = (float x / float y).ToString(Globalization.CultureInfo.InvariantCulture)
        if s.Contains "." then s else s + ".0"
    with :? DivideByZeroException -> "Attempt to divide by zero"

Console.OutputEncoding <- Text.UTF8Encoding(false)
printfn "%s" (divCheck 0 40)
printfn "%s" (divCheck 40 0)
