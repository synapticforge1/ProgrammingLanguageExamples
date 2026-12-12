// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Transliterated from main_cs.cs (Rosetta Code has no F# solution); SHA-256 comes from System.Security.Cryptography. Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Security.Cryptography
open System.Text

let hash = SHA256.HashData(Encoding.UTF8.GetBytes("Rosetta code"))
printfn "%s" (Convert.ToHexString(hash).ToLowerInvariant())
