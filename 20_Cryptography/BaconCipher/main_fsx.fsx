// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text

let codes =
    dict [
        'a', "AAAAA"; 'b', "AAAAB"; 'c', "AAABA"; 'd', "AAABB"; 'e', "AABAA"
        'f', "AABAB"; 'g', "AABBA"; 'h', "AABBB"; 'i', "ABAAA"; 'j', "ABAAB"
        'k', "ABABA"; 'l', "ABABB"; 'm', "ABBAA"; 'n', "ABBAB"; 'o', "ABBBA"
        'p', "ABBBB"; 'q', "BAAAA"; 'r', "BAAAB"; 's', "BAABA"; 't', "BAABB"
        'u', "BABAA"; 'v', "BABAB"; 'w', "BABBA"; 'x', "BABBB"; 'y', "BBAAA"
        'z', "BBAAB"; ' ', "BBBAA"  // use ' ' to denote any non-letter
    ]

let baconEncode (plainText: string) (message: string) : string =
    let sb = StringBuilder()
    for c in plainText.ToLower() do
        if c >= 'a' && c <= 'z' then sb.Append(codes.[c]) |> ignore
        else sb.Append(codes.[' ']) |> ignore
    let et = sb.ToString()
    let out = StringBuilder()
    let mutable count = 0
    let mutable fin = false
    for c in message.ToLower() do
        if not fin then
            if c >= 'a' && c <= 'z' then
                if et.[count] = 'A' then out.Append(c) |> ignore
                else out.Append(System.Char.ToUpper c) |> ignore  // upper case equivalent
                count <- count + 1
                if count = et.Length then fin <- true
            else
                out.Append(c) |> ignore
    out.ToString()

let baconDecode (message: string) : string =
    let sb = StringBuilder()
    for c in message do
        if c >= 'a' && c <= 'z' then sb.Append('A') |> ignore
        elif c >= 'A' && c <= 'Z' then sb.Append('B') |> ignore
    let et = sb.ToString()
    let out = StringBuilder()
    for i in 0 .. 5 .. et.Length - 5 do
        let quintet = et.Substring(i, 5)
        for kv in codes do
            if kv.Value = quintet then out.Append(kv.Key) |> ignore
    out.ToString()

let plainText = "the quick brown fox jumps over the lazy dog"
let message =
    "bacon's cipher is a method of steganography created by francis bacon. " +
    "this task is to implement a program for encryption and decryption of " +
    "plaintext using the simple alphabet of the baconian cipher or some " +
    "other kind of representation of this alphabet (make anything signify anything). " +
    "the baconian alphabet may optionally be extended to encode all lower " +
    "case characters individually and/or adding a few punctuation characters " +
    "such as the space."
let cipherText = baconEncode plainText message
printfn "Cipher text ->\n%s" cipherText
let decodedText = baconDecode cipherText
printfn "\nHidden text ->\n%s" decodedText
