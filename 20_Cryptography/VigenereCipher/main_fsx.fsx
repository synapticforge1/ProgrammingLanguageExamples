// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let encrypt (message: string) (key: string) =
    // Converted to uppercase, non-alpha characters stripped out.
    message.ToUpper()
    |> Seq.filter (fun c -> c >= 'A' && c <= 'Z')
    |> Seq.mapi (fun i c -> char ((int c + int key.[i % key.Length] - 2 * int 'A') % 26 + int 'A'))
    |> Seq.toArray
    |> System.String

let decrypt (message: string) (key: string) =
    message
    |> Seq.mapi (fun i c -> char ((int c - int key.[i % key.Length] + 26) % 26 + int 'A'))
    |> Seq.toArray
    |> System.String

let text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!"
let key = "VIGENERECIPHER"

let encr = encrypt text key
let decr = decrypt encr key

printfn "%s" text
printfn "Encrypted: %s" encr
printfn "Decrypted: %s" decr
