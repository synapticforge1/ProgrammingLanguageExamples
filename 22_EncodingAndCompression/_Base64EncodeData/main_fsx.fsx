// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let input = File.ReadAllBytes "rsc/favicon.ico"
printfn "%s" (Convert.ToBase64String input)
