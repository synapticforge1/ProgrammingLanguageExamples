// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let show (v: obj) =
    match v with
    | :? string as s -> $"'{s}'"
    | _ -> string v

// F# compares strings with String.CompareOrdinal, numbers numerically.
let compare (a: 'T when 'T : comparison) (b: 'T) =
    printfn ""
    if a < b then printfn "%s is strictly less than %s" (show (box a)) (show (box b))
    if a <= b then printfn "%s is less than or equal to %s" (show (box a)) (show (box b))
    if a > b then printfn "%s is strictly greater than %s" (show (box a)) (show (box b))
    if a >= b then printfn "%s is greater than or equal to %s" (show (box a)) (show (box b))
    if a = b then printfn "%s is equal to %s" (show (box a)) (show (box b))
    if a <> b then printfn "%s is not equal to %s" (show (box a)) (show (box b))

compare "YUP" "YUP"
compare "BALL" "BELL"
compare "24" "123"
compare 24 123
compare 5 5
