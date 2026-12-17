// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Transliterated from main_py.py (Rosetta Code has no F# script solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let rec F n = if n = 0 then 1 else n - M (F (n - 1))
and M n = if n = 0 then 0 else n - F (M (n - 1))

printfn "[%s]" (String.concat ", " [ for i in 0 .. 19 -> string (F i) ])
printfn "[%s]" (String.concat ", " [ for i in 0 .. 19 -> string (M i) ])
