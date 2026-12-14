// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c"

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
let minstdShuffle (s: string) : string =
    let chars = s.ToCharArray()
    let mutable state = 1L
    for i in chars.Length - 1 .. -1 .. 1 do
        state <- state * 48271L % 2147483647L
        let j = int (state % int64 (i + 1))
        let t = chars.[i]
        chars.[i] <- chars.[j]
        chars.[j] <- t
    System.String(chars)

let encode (plaintext: string) (key: string) : string =
    plaintext |> Seq.map (fun c -> key.[printable.IndexOf c]) |> Seq.toArray |> System.String

let decode (ciphertext: string) (key: string) : string =
    ciphertext |> Seq.map (fun c -> printable.[key.IndexOf c]) |> Seq.toArray |> System.String

let exampleKey = minstdShuffle printable
let original = "A simple example."
let encoded = encode original exampleKey
let decoded = decode encoded exampleKey
stdout.Write("The original is: " + original + "\n")
stdout.Write("Encoding it with the key: " + exampleKey + "\n")
stdout.Write("Gives: " + encoded + "\n")
stdout.Write("Decoding it by the same key gives: " + decoded + "\n")
