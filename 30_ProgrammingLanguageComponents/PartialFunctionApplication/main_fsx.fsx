// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let partial f g = fun x -> f g x

let fs f (x: int list) = List.map f x
let f1 a = a * 2
let f2 a = a * a

let fsf1 = partial fs f1
let fsf2 = partial fs f2

let show (a: int list) = printfn "[%s]" (a |> List.map string |> String.concat ", ")

show (fsf1 [ 1; 2; 3; 4 ])
show (fsf2 [ 1; 2; 3; 4 ])
