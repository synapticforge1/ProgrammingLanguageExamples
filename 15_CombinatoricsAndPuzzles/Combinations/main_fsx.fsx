// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let rec comb (n: int) (m: int) (start: int) : int list list =
    if m = 0 then [ [] ]
    else
        [ for j in start .. n - 1 do
            for rest in comb n (m - 1) (j + 1) do
                yield j :: rest ]

for c in comb 5 3 0 do
    printfn "%s" (c |> List.map string |> String.concat " ")
