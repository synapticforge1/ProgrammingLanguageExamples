// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let unityRoots (n: int) =
    [ for k in 1 .. n - 1 ->
        let a = float (k * 2) * Math.PI / float n
        let r = if abs (cos a) < 1e-6 then 0.0 else cos a
        let i = if abs (sin a) < 1e-6 then 0.0 else sin a
        if i = 0.0 then fmt r
        elif r = 0.0 then fmt i + "i"
        else fmt r + " + " + fmt i + "i" ]

for n in 1 .. 5 do
    printfn "[%s]" (String.Join(", ", "1" :: unityRoots n))
