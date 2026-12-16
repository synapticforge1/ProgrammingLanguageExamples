// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no built-in eval (the F# Interactive service is not used here), so a small evaluator parses and
// evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
open System

type Parser(s: string, env: Map<string, int64>) =
    let mutable pos = 0

    member _.Pos = pos

    member _.Skip() =
        while pos < s.Length && s.[pos] = ' ' do
            pos <- pos + 1

    member this.ParseAtom() : int64 =
        this.Skip()
        if pos < s.Length && Char.IsAsciiDigit s.[pos] then
            let mutable v = 0L
            while pos < s.Length && Char.IsAsciiDigit s.[pos] do
                v <- v * 10L + int64 (int s.[pos] - int '0')
                pos <- pos + 1
            v
        elif pos < s.Length && (Char.IsAsciiLetter s.[pos] || s.[pos] = '_') then
            let start = pos
            while pos < s.Length && (Char.IsAsciiLetterOrDigit s.[pos] || s.[pos] = '_') do
                pos <- pos + 1
            match Map.tryFind (s.Substring(start, pos - start)) env with
            | Some v -> v
            | None -> failwith "unbound name"
        elif pos < s.Length && s.[pos] = '(' then
            pos <- pos + 1
            let v = this.ParsePower()
            this.Skip()
            if pos >= s.Length || s.[pos] <> ')' then failwith "expected )"
            pos <- pos + 1
            v
        else
            failwith "syntax error"

    // power := atom [ "**" power ]   (right associative)
    member this.ParsePower() : int64 =
        let b = this.ParseAtom()
        this.Skip()
        if pos + 1 < s.Length && s.[pos] = '*' && s.[pos + 1] = '*' then
            pos <- pos + 2
            let e = this.ParsePower()
            let mutable r = 1L
            for _ in 1L .. e do
                r <- r * b
            r
        else
            b

let evalIn (code: string) (env: Map<string, int64>) : int64 =
    let p = Parser(code, env)
    let v = p.ParsePower()
    p.Skip()
    if p.Pos <> code.Length then failwith "trailing input"
    v

let evalWithX (code: string) (a: int64) (b: int64) : int64 =
    evalIn code (Map.ofList [ "x", b ]) - evalIn code (Map.ofList [ "x", a ])

printfn "%d" (evalWithX "2 ** x" 3L 5L)
