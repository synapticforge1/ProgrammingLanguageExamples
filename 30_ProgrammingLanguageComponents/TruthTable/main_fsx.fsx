// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
type Evaluator(text: string, env: Map<char, int>) =
    let mutable pos = 0
    member this.Peek() : char =
        while pos < text.Length && text.[pos] = ' ' do pos <- pos + 1
        if pos < text.Length then text.[pos] else '\000'
    member this.ParseOr() : int =
        let mutable v = this.ParseXor()
        while this.Peek() = '|' do
            pos <- pos + 1
            v <- v ||| this.ParseXor()
        v
    member this.ParseXor() : int =
        let mutable v = this.ParseAnd()
        while this.Peek() = '^' do
            pos <- pos + 1
            v <- v ^^^ this.ParseAnd()
        v
    member this.ParseAnd() : int =
        let mutable v = this.ParseAtom()
        while this.Peek() = '&' do
            pos <- pos + 1
            v <- v &&& this.ParseAtom()
        v
    member this.ParseAtom() : int =
        let c = this.Peek()
        pos <- pos + 1
        if c = '(' then
            let v = this.ParseOr()
            this.Peek() |> ignore
            pos <- pos + 1 // the closing parenthesis
            v
        else env.[c]

let rec loop () =
    printf "\nBoolean expression: "
    let line = stdin.ReadLine()
    let bexp = if isNull line then "" else line.Trim()
    if bexp <> "" then
        let names = bexp |> Seq.filter System.Char.IsLetter |> Seq.distinct |> List.ofSeq
        let n = names.Length
        printfn ""
        printfn "%s : %s" (names |> List.map string |> String.concat " ") bexp
        for mask in 0 .. (1 <<< n) - 1 do
            let values = [ for i in 0 .. n - 1 -> (mask >>> (n - 1 - i)) &&& 1 ]
            let env = List.zip names values |> Map.ofList
            printfn "%s : %d" (values |> List.map string |> String.concat " ") (Evaluator(bexp, env).ParseOr())
        loop ()
loop ()
printfn ""
printfn "Thank you"
