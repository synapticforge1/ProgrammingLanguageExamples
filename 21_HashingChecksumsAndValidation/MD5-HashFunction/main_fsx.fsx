// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hash comes from the standard library (System.Security.Cryptography).
open System
open System.Text
open System.Security.Cryptography

let msg = "Hello, World!"
let digest = MD5.HashData(Encoding.UTF8.GetBytes msg)

printfn "Original Text: %s" msg
printfn "MD5 Hash:      %s" (Convert.ToHexString(digest).ToLowerInvariant())
