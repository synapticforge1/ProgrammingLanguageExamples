// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_cs.cs.
let encryptTransposition (key: int) (message: string) : string =
    let clean = message.Replace(" ", "")
    let rows = (clean.Length + key - 1) / key
    let padded = clean.PadRight(rows * key, 'X')
    let sb = System.Text.StringBuilder()
    for col in 0 .. key - 1 do
        for row in 0 .. rows - 1 do
            sb.Append(padded.[col + row * key]) |> ignore
    sb.ToString()

let decryptTransposition (key: int) (ciphertext: string) : string =
    let rows = (ciphertext.Length + key - 1) / key
    let grid = Array.create ciphertext.Length ' '
    let mutable idx = 0
    for col in 0 .. key - 1 do
        for row in 0 .. rows - 1 do
            let index = col + row * key
            if idx < ciphertext.Length then
                grid.[index] <- ciphertext.[idx]
                idx <- idx + 1
    System.String(grid)

let key = 4
let original = "MEETMEATTHEPARK"
let encrypted = encryptTransposition key original
let decrypted = decryptTransposition key encrypted
printfn "Key:       %d" key
printfn "Original:  %s" original
printfn "Encrypted: %s" encrypted
printfn "Decrypted: %s" decrypted
