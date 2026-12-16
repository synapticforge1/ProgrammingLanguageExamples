// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Collections.Generic

type Rule = { State: string; Read: string; Write: string; Dir: string; Next: string }

let parse (lines: string list) : Rule list =
    lines
    |> List.map (fun l ->
        let p = l.Split([| ' ' |], StringSplitOptions.RemoveEmptyEntries)
        { State = p.[0]; Read = p.[1]; Write = p.[2]; Dir = p.[3]; Next = p.[4] })

let runUtm (halt: string) (state: string) (blank: string) (tapeIn: string list) (ruleLines: string list) =
    let rules = Dictionary<string * string, Rule>()
    for r in parse ruleLines do rules.[(r.State, r.Read)] <- r
    let tape = List<string>(if tapeIn.IsEmpty then [ blank ] else tapeIn)
    let mutable pos = 0
    let mutable st = state
    let mutable running = true
    while running do
        let sb = System.Text.StringBuilder()
        sb.Append(st).Append(" \t ") |> ignore
        for i in 0 .. tape.Count - 1 do
            if i = pos then sb.Append("[").Append(tape.[i]).Append("] ") |> ignore
            else sb.Append(tape.[i]).Append(" ") |> ignore
        printfn "%s" (sb.ToString())

        if st = halt then running <- false
        else
            match rules.TryGetValue((st, tape.[pos])) with
            | false, _ -> running <- false
            | true, rule ->
                tape.[pos] <- rule.Write
                if rule.Dir = "left" then
                    if pos > 0 then pos <- pos - 1 else tape.Insert(0, blank)
                if rule.Dir = "right" then
                    pos <- pos + 1
                    if pos >= tape.Count then tape.Add blank
                st <- rule.Next

printfn "incr machine\n"
runUtm "qf" "q0" "B" [ "1"; "1"; "1" ] [ "q0 1 1 right q0"; "q0 B 1 stay  qf" ]

printfn "\nbusy beaver\n"
runUtm "halt" "a" "0" [] [
    "a 0 1 right b"
    "a 1 1 left  c"
    "b 0 1 left  a"
    "b 1 1 right b"
    "c 0 1 left  b"
    "c 1 1 stay  halt"
]

printfn "\nsorting test\n"
runUtm "STOP" "A" "0" ("2 2 2 1 2 2 1 2 1 2 1 2 1 2".Split(' ') |> List.ofArray) [
    "A 1 1 right A"
    "A 2 3 right B"
    "A 0 0 left  E"
    "B 1 1 right B"
    "B 2 2 right B"
    "B 0 0 left  C"
    "C 1 2 left  D"
    "C 2 2 left  C"
    "C 3 2 left  E"
    "D 1 1 left  D"
    "D 2 2 left  D"
    "D 3 1 right A"
    "E 1 1 left  E"
    "E 0 0 right STOP"
]
