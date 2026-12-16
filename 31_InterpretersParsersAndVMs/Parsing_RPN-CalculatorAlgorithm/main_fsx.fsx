// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's float repr: ToString("R") is the shortest text that reads back; ".0" is added to whole numbers.
open System

let repr (v: float) =
    let s = v.ToString("R", Globalization.CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let ops : Map<string, float -> float -> float> =
    Map [ "+", (fun x y -> y + x); "-", (fun x y -> y - x); "*", (fun x y -> y * x)
          "/", (fun x y -> y / x); "^", (fun x y -> Math.Pow(y, x)) ]

let mutable a : float list = []
for c in "3 4 2 * 1 5 - 2 3 ^ ^ / +".Split(' ') do
    if ops.ContainsKey c then
        let x = List.last a
        let y = a.[a.Length - 2]
        a <- a.[0 .. a.Length - 3] @ [ ops.[c] x y ]
    else
        a <- a @ [ Double.Parse(c, Globalization.CultureInfo.InvariantCulture) ]
    printfn "%s [%s]" c (String.Join(", ", a |> List.map repr))
