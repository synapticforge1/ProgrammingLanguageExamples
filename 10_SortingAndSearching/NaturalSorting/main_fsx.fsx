// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text
open System.Text.RegularExpressions

let acc = [| "À"; "A"; "Á"; "A"; "Â"; "A"; "Ã"; "A"; "Ä"; "A"; "Å"; "A"; "Ç"; "C"; "È"; "E"; "É"; "E"; "Ê"; "E"; "Ë"; "E"; "Ì"; "I"; "Í"; "I"; "Î"; "I"; "Ï"; "I"; "Ñ"; "N"; "Ò"; "O"; "Ó"; "O"; "Ô"; "O"; "Õ"; "O"; "Ö"; "O"; "Ø"; "O"; "Ù"; "U"; "Ú"; "U"; "Û"; "U"; "Ü"; "U"; "Ý"; "Y"; "Ÿ"; "Y"; "à"; "a"; "á"; "a"; "â"; "a"; "ã"; "a"; "ä"; "a"; "å"; "a"; "ç"; "c"; "è"; "e"; "é"; "e"; "ê"; "e"; "ë"; "e"; "ì"; "i"; "í"; "i"; "î"; "i"; "ï"; "i"; "ñ"; "n"; "ò"; "o"; "ó"; "o"; "ô"; "o"; "õ"; "o"; "ö"; "o"; "ø"; "o"; "ù"; "u"; "ú"; "u"; "û"; "u"; "ü"; "u"; "ý"; "y"; "ÿ"; "y" |]
let lig = [| "Æ"; "AE"; "Ĳ"; "IJ"; "Œ"; "OE"; "æ"; "ae"; "ĳ"; "ij"; "œ"; "oe" |]
let misc = [| "ß"; "ss"; "ſ"; "s"; "ʒ"; "s" |]

let replacePairs (s: string) (p: string[]) =
    let mutable r = s
    for i in 0 .. 2 .. p.Length - 2 do
        r <- r.Replace(p.[i], p.[i + 1])
    r

let display (s: string) =
    s.Replace("\t", "\\t").Replace("\n", "\\n").Replace("\u000b", "\\u000b").Replace("\u000c", "\\u000c").Replace("\r", "\\r")

let title (s: string) =
    let l = s.ToLowerInvariant()
    match [ "the "; "an "; "a " ] |> List.tryFind (fun p -> l.StartsWith(p, StringComparison.Ordinal)) with
    | Some p -> s.Substring(p.Length)
    | None -> s

let lists : (string list * (string -> string)) list =
    [ ([ "ignore leading spaces: 2-2"; " ignore leading spaces: 2-1"; "  ignore leading spaces: 2+0"; "   ignore leading spaces: 2+1" ], fun s -> s.TrimStart(' '))
      ([ "ignore m.a.s spaces: 2-2"; "ignore m.a.s  spaces: 2-1"; "ignore m.a.s   spaces: 2+0"; "ignore m.a.s    spaces: 2+1" ], fun s -> Regex.Replace(s, " {2,}", " "))
      ([ "Equiv. spaces: 3-3"; "Equiv.\rspaces: 3-2"; "Equiv.\fspaces: 3-1"; "Equiv.\vspaces: 3+0"; "Equiv.\nspaces: 3+1"; "Equiv.\tspaces: 3+2" ], fun s -> Regex.Replace(s, @"\s", " "))
      ([ "cASE INDEPENENT: 3-2"; "caSE INDEPENENT: 3-1"; "casE INDEPENENT: 3+0"; "case INDEPENENT: 3+1" ], fun s -> s.ToLowerInvariant())
      ([ "foo100bar99baz0.txt"; "foo100bar10baz0.txt"; "foo1000bar99baz10.txt"; "foo1000bar99baz9.txt" ], fun s -> Regex.Replace(s, @"\d+", fun (m: Match) -> m.Value.PadLeft(20, '0')))
      ([ "The Wind in the Willows"; "The 40th step more"; "The 39 steps"; "Wanda" ], title)
      ([ "Equiv. ý accents: 2-2"; "Equiv. Ý accents: 2-1"; "Equiv. y accents: 2+0"; "Equiv. Y accents: 2+1" ], fun s -> (replacePairs s acc).ToLowerInvariant())
      ([ "Ĳ ligatured ij"; "no ligature" ], fun s -> replacePairs s lig)
      ([ "Start with an ʒ: 2-2"; "Start with an ſ: 2-1"; "Start with an ß: 2+0"; "Start with an s: 2+1" ], fun s -> replacePairs s misc) ]

let stdout' = new StreamWriter(Console.OpenStandardOutput(), UTF8Encoding(false))
stdout'.NewLine <- "\n"
stdout'.WriteLine("The 9 string lists, sorted 'naturally':\n")
lists |> List.iteri (fun i (data, sel) ->
    if i > 0 then stdout'.WriteLine()
    // List.sortWith is stable; keys are compared by ordinal (code unit) order
    for s in data |> List.sortWith (fun a b -> String.CompareOrdinal(sel a, sel b)) do
        stdout'.WriteLine("'" + (if i = 2 then display s else s) + "'"))
stdout'.Flush()
