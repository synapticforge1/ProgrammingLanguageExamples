// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let charLength (s: string) =
    let mutable n = 0
    for _ in s.EnumerateRunes() do
        n <- n + 1
    n

for s in [ "Hello, World!"; "møøse"; "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" ] do
    printfn "%s: %d bytes, %d characters" s (Encoding.UTF8.GetByteCount s) (charLength s)
