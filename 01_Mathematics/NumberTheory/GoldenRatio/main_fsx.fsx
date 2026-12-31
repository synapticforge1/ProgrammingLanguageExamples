// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// 14 significant digits (D74; "E13" rounds the exact value, ties to even), in the form of Python's repr
let fmt (x: float) =
    let parts = x.ToString("E13", CultureInfo.InvariantCulture).Split('E')
    let e = Int32.Parse(parts.[1], CultureInfo.InvariantCulture)
    let d0 = parts.[0].Replace(".", "").Replace("-", "").TrimEnd('0')
    let d = if d0.Length = 0 then "0" else d0
    let sign = if x < 0.0 then "-" else ""
    if e < -4 || e >= 16 then
        let m = if d.Length > 1 then d.Substring(0, 1) + "." + d.Substring(1) else d
        sign + m + "e" + (if e < 0 then "-" else "+") + (if abs e < 10 then "0" else "") + string (abs e)
    elif e < 0 then sign + "0." + String('0', -e - 1) + d
    elif d.Length <= e + 1 then sign + d + String('0', e + 1 - d.Length) + ".0"
    else sign + d.Substring(0, e + 1) + "." + d.Substring(e + 1)

let mutable oldPhi = 1.0
let mutable phi = 1.0
let mutable iters = 0
let limit = 1e-5
let mutable go = true
while go do
    phi <- 1.0 + 1.0 / oldPhi
    iters <- iters + 1
    if abs (phi - oldPhi) <= limit then go <- false else oldPhi <- phi

printfn "Final value of phi : %s" (fmt phi)
let actualPhi = (1.0 + sqrt 5.0) / 2.0
printfn "Number of iterations : %d" iters
printfn "Error (approx) : %s" (fmt (phi - actualPhi))
