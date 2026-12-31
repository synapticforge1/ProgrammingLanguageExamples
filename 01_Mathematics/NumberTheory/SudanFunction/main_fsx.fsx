// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let rec F (n: int) (x: int) (y: int) : int =
    if n = 0 then x + y
    elif y = 0 then x
    else F (n - 1) (F n x (y - 1)) (F n x (y - 1) + y)

printfn "F(1,3,3) =  %d" (F 1 3 3)
