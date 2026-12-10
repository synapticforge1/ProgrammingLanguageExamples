// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

type Node = { Text: string; Level: int; Parent: int }

// like the Python split_line: all-blank lines give (line, " ")
let splitLine (line: string) : string * string =
    match line |> Seq.tryFindIndex (fun c -> c <> ' ' && c <> '\t') with
    | Some i -> line.Substring(0, i), line.Substring(i)
    | None -> line, " "

type Outline(text: string) =
    let lines = text.Split('\n')
    let indent =
        match lines |> Array.map (fun l -> fst (splitLine l)) |> Array.tryFind (fun b -> b.Length > 0) with
        | Some b -> b
        | None -> "    "
    do
        if indent.Contains(' ') && indent.Contains('\t') then
            failwith "Mixed tabs and spaces are not allowed"
    let nodes =
        let ns = Collections.Generic.List<Node>()
        ns.Add { Text = ""; Level = 0; Parent = -1 }
        let mutable parent = 0
        let mutable prev = 0
        for i in 0 .. lines.Length - 1 do
            let blank, content = splitLine lines.[i]
            let cur = blank.Length / indent.Length
            if cur * indent.Length <> blank.Length then
                failwithf "Invalid indentation on line %d" i
            if cur > prev then parent <- i
            elif cur < prev then parent <- ns.FindLastIndex(fun n -> n.Level = cur)
            prev <- cur
            ns.Add { Text = content; Level = cur + 1; Parent = parent }
        ns

    // mode: 0 as given, 1 ascending, 2 descending
    member private this.Render(n: int, mode: int, sb: StringBuilder) =
        for _ in 1 .. nodes.[n].Level do sb.Append(indent) |> ignore
        sb.Append(nodes.[n].Text).Append('\n') |> ignore
        let kids = [ for i in 0 .. nodes.Count - 1 do if nodes.[i].Parent = n then yield i ]
        let kids =
            match mode with
            | 1 -> kids |> List.sortWith (fun a b -> String.CompareOrdinal(nodes.[a].Text, nodes.[b].Text))
            | 2 -> kids |> List.sortWith (fun a b -> String.CompareOrdinal(nodes.[b].Text, nodes.[a].Text))
            | _ -> kids
        for k in kids do this.Render(k, mode, sb)

    member this.Str(mode: int) =
        let sb = StringBuilder()
        this.Render(0, mode, sb)
        sb.ToString()

let spaces = Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
let tabs = Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")
printfn "Given the text containing spaces: %s" (spaces.Str 0)
printfn "The ascending sorted text is: %s" (spaces.Str 1)
printfn "The descending sorted text is: %s" (spaces.Str 2)
printfn "Given the text containing tabs: %s" (tabs.Str 0)
printfn "The ascending sorted text is: %s" (tabs.Str 1)
printfn "The descending sorted text is: %s" (tabs.Str 2)

printfn "Trying to parse the first bad outline:"
try Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu") |> ignore
with e -> printfn "Error: %s" e.Message
printfn "Trying to parse the second bad outline:"
try Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon") |> ignore
with e -> printfn "Error: %s" e.Message
