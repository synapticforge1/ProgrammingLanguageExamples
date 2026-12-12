// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Security.Cryptography
open System.Text

let input = UTF8Encoding().GetBytes("Ars longa, vita brevis")
let output = SHA1.HashData(input)
Console.WriteLine(BitConverter.ToString(output).Replace("-", "").ToLowerInvariant())
