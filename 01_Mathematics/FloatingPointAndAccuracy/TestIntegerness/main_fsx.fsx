// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of floats; System.Numerics.Complex would work the same way.
let isint (re: float) (im: float) =
    im = 0.0 && not (System.Double.IsNaN re) && not (System.Double.IsInfinity re) && re = System.Math.Floor re

let py b = if b then "True" else "False"

let list = [ (1.0, 0.0); (2.0, 0.0); (3.0, 0.0); (4.1, 0.0); (3.0, 4.0); (5.6, 0.0) ]
printfn "[%s]" (list |> List.map (fun (r, i) -> py (isint r i)) |> String.concat ", ")

printfn "%s" (py (isint 25.000000 0.0))
printfn "%s" (py (isint 24.999999 0.0))
printfn "%s" (py (isint 25.000100 0.0))
printfn "%s" (py (isint -2.1e120 0.0))
printfn "%s" (py (isint -5e-2 0.0))
printfn "%s" (py (isint nan 0.0))
printfn "%s" (py (isint infinity 0.0))
printfn "%s" (py (isint 5.0 0.0))
printfn "%s" (py (isint 5.0 -5.0))
