// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
open System

let swapcase (s: string) =
    s |> String.map (fun c -> if Char.IsUpper c then Char.ToLower c else Char.ToUpper c)

let capitalize (s: string) =
    if s = "" then s else s.Substring(0, 1).ToUpper() + s.Substring(1).ToLower()

// like Python's str.title(): a letter after a non-letter starts a word
let title (s: string) =
    let sb = Text.StringBuilder()
    let mutable prevAlpha = false
    for c in s do
        let a = Char.IsLetter c
        sb.Append(if a then (if prevAlpha then Char.ToLower c else Char.ToUpper c) else c) |> ignore
        prevAlpha <- a
    sb.ToString()

// like Python's string.capwords(): capitalize each space-separated word
let capwords (s: string) = s.Split(' ') |> Array.map capitalize |> String.concat " "

let s = "alphaBETA"
let upper = s.ToUpper()
let lower = s.ToLower()
printfn "%s" upper
printfn "%s" lower
printfn "%s" (swapcase s)
printfn "%s" (capitalize "fOo bAR")
printfn "%s" (title "fOo bAR")
printfn "%s" (capwords "fOo bAR")
printfn "%s" (title "foo's bar")
printfn "%s" (capwords "foo's bar")
