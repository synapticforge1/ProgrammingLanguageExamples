// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text

let separator = '|'
let escape = '^'
let input = "one^|uno||three^^^^|four^^^|^cuatro|"

let tokenize (s: string) : string list =
    let tokens = System.Collections.Generic.List<string>()
    let mutable token = StringBuilder()
    let mutable i = 0
    while i < s.Length do
        let ch = s.[i]
        i <- i + 1
        if ch = separator then
            tokens.Add(token.ToString())
            token <- StringBuilder()
        elif ch = escape then
            if i < s.Length then
                token.Append(s.[i]) |> ignore
                i <- i + 1
        else
            token.Append(ch) |> ignore
    tokens.Add(token.ToString())
    List.ofSeq tokens

let tokens = tokenize input
printfn "[%s]" (tokens |> List.map (fun t -> "'" + t + "'") |> String.concat ", ")
