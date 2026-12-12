// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let src = "rsc/unixdict.txt"

let digitOf c =
    match c with
    | 'a' | 'b' | 'c' -> '2'
    | 'd' | 'e' | 'f' -> '3'
    | 'g' | 'h' | 'i' -> '4'
    | 'j' | 'k' | 'l' -> '5'
    | 'm' | 'n' | 'o' -> '6'
    | 'p' | 'q' | 'r' | 's' -> '7'
    | 't' | 'u' | 'v' -> '8'
    | 'w' | 'x' | 'y' | 'z' -> '9'
    | _ -> ' '

let toNumber (w: string) = String(Array.map digitOf (w.ToCharArray()))
let representable (w: string) = w |> Seq.forall (fun c -> digitOf c <> ' ')

let all =
    (File.ReadAllText src).ToLower().Split([| ' '; '\t'; '\r'; '\n' |], StringSplitOptions.RemoveEmptyEntries)
let words = all |> Array.filter representable
let wordSet = Set.ofArray words
let num2words =
    words
    |> Array.toList
    |> List.groupBy toNumber
    |> Map.ofList
let join (ws: string list) = String.Join(", ", ws)

let moreThanOne = num2words |> Map.filter (fun _ v -> v.Length > 1) |> Map.count
let maxPerNum = num2words |> Map.fold (fun m _ v -> max m v.Length) 0

printfn "Read %d words from '%s'" all.Length src
printfn ""
printfn "There are %d words in %s which can be represented by the Textonyms mapping." words.Length src
printfn "They require %d digit combinations to represent them." num2words.Count
printfn "%d digit combinations represent Textonyms." moreThanOne
printfn ""
printfn "The numbers mapping to the most words map to %d words each:" maxPerNum
for KeyValue(k, v) in num2words do
    if v.Length = maxPerNum then printfn "  %s maps to: %s" k (join v)

// Interactive conversions: fixed moves instead of stdin, so the output is deterministic
let script = [ "269"; "paw"; "home"; "12"; "9999999999"; "" ]
let mutable running = true
for move in script do
    if running then
        printfn ""
        printfn "Type a number or a word to get the translation and textonyms: %s" move
        if move = "" then
            printfn "Thank you"
            running <- false
        elif move |> Seq.forall (fun c -> c >= '2' && c <= '9') then
            match Map.tryFind move num2words with
            | Some v -> printfn "  Number %s has the following textonyms in the dictionary: %s" move (join v)
            | None -> printfn "  Number %s has no textonyms in the dictionary." move
        elif move |> Seq.forall (fun c -> c >= 'a' && c <= 'z') then
            let num = toNumber move
            let found = match Map.tryFind num num2words with Some v -> join v | None -> ""
            printfn "  Word %s is%s in the dictionary and is number %s with textonyms: %s"
                move (if Set.contains move wordSet then "" else "n't") num found
        else
            printfn "  I don't understand '%s'" move
