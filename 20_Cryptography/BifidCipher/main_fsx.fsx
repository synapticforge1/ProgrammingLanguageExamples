// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

type Square(square: string) =
    let dim = int (Math.Ceiling(Math.Sqrt(float square.Length)))
    member _.Dim = dim
    member _.Contains(ch: char) = square.IndexOf ch >= 0
    // J shares the cell of I in a 5 x 5 square
    member _.Encode(ch: char) =
        let c = if dim = 5 && ch = 'J' then 'I' else ch
        let idx = square.IndexOf c
        (idx / dim, idx % dim)
    member _.Decode(row: int, col: int) = square.[row * dim + col]
    // Prints the square the way Python's pprint prints a tuple of tuples.
    member _.Display() =
        for r in 0 .. dim - 1 do
            let cells = [ for c in 0 .. dim - 1 -> sprintf "'%c'" square.[r * dim + c] ] |> String.concat ", "
            printfn "%s%s%s" (if r = 0 then "((" else " (") cells (if r = dim - 1 then "))" else "),")

type Bifid(square: Square) =
    // Characters that are not in the square (spaces) are ignored.
    member _.Keep(text: string) =
        text |> Seq.filter (fun ch -> square.Contains ch || (square.Dim = 5 && ch = 'J')) |> Seq.toArray

    member this.Encrypt(text: string) =
        let chars = this.Keep text
        let coords = chars |> Array.map square.Encode
        let buffer = Array.append (coords |> Array.map fst) (coords |> Array.map snd)
        buffer
        |> Array.chunkBySize 2
        |> Array.filter (fun p -> p.Length = 2)
        |> Array.map (fun p -> square.Decode(p.[0], p.[1]))
        |> String

    member this.Decrypt(text: string) =
        let chars = this.Keep text
        let coords = chars |> Array.map square.Encode
        let buffer = coords |> Array.collect (fun (r, c) -> [| r; c |])
        let n = chars.Length
        [| for i in 0 .. n - 1 -> square.Decode(buffer.[i], buffer.[n + i]) |] |> String

let runTest (alphabet: string) (message: string) =
    let square = Square(alphabet)
    let bifid = Bifid(square)
    square.Display()
    printfn "Message  : %s" message
    let encrypted = bifid.Encrypt message
    printfn "Encrypted: %s" encrypted
    printfn "Decrypted: %s" (bifid.Decrypt encrypted)
    printfn ""

Console.OutputEncoding <- Text.UTF8Encoding(false)
let text = "The invasion will start on the first of January"
runTest "ABCDEFGHIKLMNOPQRSTUVWXYZ" "ATTACKATDAWN"
runTest "BGWKZQPNDSIOAXEFCLUMTHYVR" "FLEEATONCE"
runTest "ABCDEFGHIKLMNOPQRSTUVWXYZ" "FLEEATONCE"
runTest "PLAYFIREXMBCDGHKNOQSTUVWZ" (text.ToUpper().Replace("J", "I"))
runTest "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789" (text.ToUpper())
