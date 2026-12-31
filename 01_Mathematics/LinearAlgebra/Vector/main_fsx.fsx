// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
open System
open System.Globalization

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

// the vector of the given slope and length, as main_py.py builds it
let fromSlope slope length =
    let angle = Math.Atan slope
    (length * Math.Sin angle, length * Math.Cos angle)

let add (ax, ay) (bx, by) =
    (ax+bx, ay+by)

let sub (ax, ay) (bx, by) =
    (ax-bx, ay-by)

let mul (ax, ay) c =
    (ax*c, ay*c)

let div (ax, ay) c =
    (ax/c, ay/c)

let show (x: float, y: float) =
    printfn "Vector(slope=%s, length=%s)" (fmt (y / x)) (fmt (Math.Sqrt (x * x + y * y)))

let v1 = fromSlope 1.0 1.0
printfn "Pretty print:"
show v1
printfn ""
printfn "Addition:"
let v2 = add v1 v1
show v2
printfn ""
printfn "Subtraction:"
show (sub v2 v1)
printfn ""
printfn "Multiplication:"
show (mul v1 2.0)
printfn ""
printfn "Division:"
show (div v2 2.0)
