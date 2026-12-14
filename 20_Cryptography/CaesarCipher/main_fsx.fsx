// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let encryptChar (code: int) (ch: char) : char =
    if not (System.Char.IsLetter ch) then ch
    else
        let offset = if System.Char.IsUpper ch then 'A' else 'a'
        char ((int ch + code - int offset) % 26 + int offset)

let encrypt (input: string) (code: int) : string =
    input |> String.map (encryptChar code)

let decrypt (input: string) (code: int) : string =
    encrypt input (26 - code)

let testCase = "The quick brown fox jumped over the lazy dogs"

// The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
printfn "%s" (encrypt "HI" 2)
printfn "%s" (encrypt "HI" 20)

printfn "%s" testCase
let enc = encrypt testCase 11
printfn "%s" enc
printfn "%s" (decrypt enc 11)
