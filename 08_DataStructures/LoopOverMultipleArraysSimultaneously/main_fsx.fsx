// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let a1 = [| 'a'; 'b'; 'c' |]
let a2 = [| 'A'; 'B'; 'C' |]
let a3 = [| 1; 2; 3 |]
for i in 0 .. a1.Length - 1 do
    printfn "%c%c%d" a1.[i] a2.[i] a3.[i]
