// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let flip (s: string) = s |> String.map (fun c -> if c = '0' then '1' else '0')

let mutable m = "0"
printfn "%s" m
for _ in 0 .. 5 do
    m <- m + flip m
    printfn "%s" m
