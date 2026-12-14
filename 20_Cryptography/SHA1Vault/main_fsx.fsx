// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_cs.cs. The SHA-1 is System.Security.Cryptography.
open System
open System.Security.Cryptography
open System.Text

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
let sha1Xor (data: byte[]) (key: string) : byte[] =
    let mask = SHA1.HashData(Encoding.UTF8.GetBytes key)
    data |> Array.mapi (fun i b -> b ^^^ mask.[i % mask.Length])

Console.OutputEncoding <- UTF8Encoding(false)
let text = "Default Secret Message"
let key = "standard-key"
let enc = sha1Xor (Encoding.UTF8.GetBytes text) key
let dec = sha1Xor enc key
printfn "Message:   %s" text
printfn "Encrypted: %s" ((Convert.ToHexString enc).ToLowerInvariant())
printfn "Decrypted: %s" (Encoding.UTF8.GetString dec)
