// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let STX = '\002'
let ETX = '\003'

// Rotate a string one place to the right (last character to the front).
let rotate (a: string) = string a.[a.Length - 1] + a.Substring(0, a.Length - 1)

let bwt (s: string) : string =
    if s |> Seq.exists (fun c -> c = STX || c = ETX) then
        failwith "String can't contain STX or ETX"
    let ss = string STX + s + string ETX
    let table =
        List.unfold (fun (cur: string, i) -> if i = ss.Length then None else Some (cur, (rotate cur, i + 1))) (ss, 0)
        |> List.sortWith (fun a b -> String.CompareOrdinal(a, b))
    table |> List.map (fun row -> row.[row.Length - 1]) |> Array.ofList |> String

let ibwt (r: string) : string =
    let len = r.Length
    let mutable table = List.replicate len ""
    for _ in 1 .. len do
        table <-
            table
            |> List.mapi (fun j row -> string r.[j] + row)
            |> List.sortWith (fun a b -> String.CompareOrdinal(a, b))
    match table |> List.tryFind (fun row -> row.[row.Length - 1] = ETX) with
    | Some row -> row.Substring(1, len - 2)
    | None -> ""

let makePrintable (s: string) = s.Replace(STX, '^').Replace(ETX, '|')

let tests =
    [ "banana"
      "appellee"
      "dogwood"
      "TO BE OR NOT TO BE OR WANT TO BE OR NOT?"
      "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES"
      "\002ABC\003" ]

for test in tests do
    printfn "%s" (makePrintable test)
    printf " --> "
    try
        let t = bwt test
        printfn "%s" (makePrintable t)
        printfn " --> %s\n" (ibwt t)
    with e -> printfn "%s" e.Message
