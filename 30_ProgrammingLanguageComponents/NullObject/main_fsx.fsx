// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let x : string = null
if isNull x then
    printfn "x is None"
else
    printfn "x is not None"
