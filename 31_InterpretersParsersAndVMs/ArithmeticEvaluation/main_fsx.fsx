// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no F# solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Collections.Generic
open System.Globalization

type Node =
    | Leaf of float
    | Bin of char * Node * Node

let rec eval node =
    match node with
    | Leaf v -> v
    | Bin (op, l, r) ->
        let a = eval l
        let b = eval r
        match op with
        | '+' -> a + b
        | '-' -> a - b
        | '*' -> a * b
        | _ -> a / b

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
let stackPrec op = if op = '(' then 0 elif op = '+' || op = '-' then 2 else 3
// precedence an arriving operator reduces against (index 2 of main_py's tuple)
let arrivePrec op = if op = '(' then 8 elif op = '+' || op = '-' then 2 else 3

type Yaccer() =
    let operstak = List<char>()
    let nodestak = List<Node>()
    let mutable expectValue = true // state1 (a value or open paren) versus state2 (an operator or close paren)

    member _.SyntaxErr(c: string) = printfn "parse error - near operator \"%s\"" c

    member _.Redeuce(precidence: int) =
        let mutable go = true
        while go && operstak.Count > 0 do
            let tailOper = operstak.[operstak.Count - 1]
            if stackPrec tailOper < precidence then go <- false
            else
                operstak.RemoveAt(operstak.Count - 1)
                let vrgt = nodestak.[nodestak.Count - 1]
                let vlft = nodestak.[nodestak.Count - 2]
                nodestak.RemoveRange(nodestak.Count - 2, 2)
                nodestak.Add(Bin (tailOper, vlft, vrgt))

    member this.V(valStrg: string) =
        if not expectValue then this.SyntaxErr valStrg
        else
            nodestak.Add(Leaf (Double.Parse(valStrg, CultureInfo.InvariantCulture)))
            expectValue <- false

    member this.O(operchar: char) =
        if expectValue then this.SyntaxErr (string operchar)
        else
            this.Redeuce(arrivePrec operchar)
            operstak.Add operchar
            expectValue <- true

    member this.Po(operchar: char) =
        if not expectValue then this.SyntaxErr (string operchar)
        else
            this.Redeuce(arrivePrec operchar)
            operstak.Add operchar
            expectValue <- true

    member this.Pc(operchar: char) =
        if expectValue then this.SyntaxErr (string operchar)
        else
            this.Redeuce 1
            if operstak.Count > 0 then operstak.RemoveAt(operstak.Count - 1) // pop off open parenthesis
            else printfn "Error - no open parenthesis matches close parens."
            expectValue <- false

    member this.End() =
        this.Redeuce 0
        let n = nodestak.[nodestak.Count - 1]
        nodestak.RemoveAt(nodestak.Count - 1)
        n

let lex (exprssn: string) (p: Yaccer) =
    let mutable bgn = -1
    let mutable cp = -1
    for c in exprssn do
        cp <- cp + 1
        if "+-/*()".IndexOf c >= 0 then
            if bgn >= 0 then
                p.V(exprssn.Substring(bgn, cp - bgn))
                bgn <- -1
            if c = '(' then p.Po c
            elif c = ')' then p.Pc c
            else p.O c
        elif c = ' ' || c = '\t' then
            if bgn >= 0 then
                p.V(exprssn.Substring(bgn, cp - bgn))
                bgn <- -1
        elif c >= '0' && c <= '9' then
            if bgn < 0 then bgn <- cp
        else
            printfn "Invalid character in expression"
            if bgn >= 0 then
                p.V(exprssn.Substring(bgn, cp - bgn))
                bgn <- -1
    if bgn >= 0 then
        p.V(exprssn.Substring(bgn, cp + 1 - bgn))
        bgn <- -1
    p.End()

let fmt (x: float) =
    if x = Math.Floor x then (int64 x).ToString(CultureInfo.InvariantCulture)
    else x.ToString("R", CultureInfo.InvariantCulture)

let expr = "(1+3)*7"
let astTree = lex expr (Yaccer())
printfn "%s = %s" expr (fmt (eval astTree))
