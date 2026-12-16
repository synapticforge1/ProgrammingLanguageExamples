// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no F# solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
type Evaluator(s: string, a: int, b: int) =
    let mutable pos = 0

    member this.Peek() : char =
        while pos < s.Length && s.[pos] = ' ' do
            pos <- pos + 1
        if pos < s.Length then s.[pos] else '\000'

    member this.Unary() : int =
        let c = this.Peek()
        if c = '-' then
            pos <- pos + 1
            -(this.Unary())
        elif c >= '0' && c <= '9' then
            let mutable n = 0
            while pos < s.Length && s.[pos] >= '0' && s.[pos] <= '9' do
                n <- n * 10 + int s.[pos] - int '0'
                pos <- pos + 1
            n
        elif c >= 'a' && c <= 'z' then
            let start = pos
            while pos < s.Length && s.[pos] >= 'a' && s.[pos] <= 'z' do
                pos <- pos + 1
            let name = s.Substring(start, pos - start)
            match name with
            | "abs" ->
                if this.Peek() <> '(' then failwith "expected ("
                pos <- pos + 1
                let v = this.Expr()
                if this.Peek() <> ')' then failwith "expected )"
                pos <- pos + 1
                abs v
            | "a" -> a
            | "b" -> b
            | _ -> failwithf "unknown name %s" name
        else
            failwith "unexpected character"

    member this.Expr() : int =
        let mutable v = this.Unary()
        while this.Peek() = '*' do
            pos <- pos + 1
            v <- v * this.Unary()
        v

    member this.Run() : int =
        let v = this.Expr()
        if this.Peek() <> '\000' then failwith "trailing input"
        v

let a, b = -5, 7
printfn "%d" (Evaluator("abs(a * b)", a, b).Run())
