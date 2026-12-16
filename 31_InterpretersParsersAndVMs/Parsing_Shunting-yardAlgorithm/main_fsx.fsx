// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

// precedence and right-associativity of each token that is not a number
let opInfo (t: string) =
    match t with
    | "^" -> Some (4, true)
    | "*" | "/" -> Some (3, false)
    | "+" | "-" -> Some (2, false)
    | "(" -> Some (9, false)
    | ")" -> Some (0, false)
    | _ -> None

// the steps: token, action, RPN output, operator stack, notes
let shunting (tokens: string list) =
    let outq = ResizeArray<string>()
    let stack = ResizeArray<string>()
    let table = ResizeArray<string[]>()
    table.Add [| "TOKEN"; "ACTION"; "RPN OUTPUT"; "OP STACK"; "NOTES" |]
    let row (v: string) (action: string) (note: string) =
        table.Add [| v; action; String.Join(" ", outq); String.Join(" ", stack); note |]
    for token in tokens do
        match opInfo token with
        | None ->
            outq.Add token
            row token "Add number to output" ""
        | Some (p1, right) ->
            let mutable v = token
            let mutable note = "Pop ops from stack to output"
            let mutable go = true
            while go && stack.Count > 0 do
                let t2 = stack.[stack.Count - 1]
                let p2, _ = (opInfo t2).Value
                if not ((not right && p1 <= p2) || (right && p1 < p2)) || (token <> ")" && t2 = "(") then
                    go <- false
                else
                    stack.RemoveAt(stack.Count - 1)
                    if t2 <> "(" then
                        outq.Add t2
                        row v "(Pop op)" note
                        v <- ""
                        note <- ""
                    else
                        row v "(Pop & discard \"(\")" note
                        go <- false
            if token <> ")" then
                stack.Add token
                row v "Push op token to stack" ""
            else
                row v "Discard \")\"" ""
    let mutable note = "Drain stack to output"
    while stack.Count > 0 do
        outq.Add stack.[stack.Count - 1]
        stack.RemoveAt(stack.Count - 1)
        row "" "(Pop op)" note
        note <- ""
    table

let infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"
printfn "For infix expression: '%s'\n" infix
let rp = shunting (infix.Trim().Split([| ' ' |], StringSplitOptions.RemoveEmptyEntries) |> List.ofArray)
let widths = [| for i in 0 .. 4 -> rp |> Seq.map (fun r -> r.[i].Length) |> Seq.max |]
let head =
    rp.[0]
    |> Array.mapi (fun i c ->
        let pad = widths.[i] - c.Length
        String(' ', pad / 2) + c + String(' ', pad - pad / 2))
printfn "%s" (String.Join(" ", head))
for r in Seq.skip 1 rp do
    printfn "%s" (String.Join(" ", r |> Array.mapi (fun i c -> c.PadRight widths.[i])))
printfn "\n The final output RPN is: '%s'" rp.[rp.Count - 1].[2]
