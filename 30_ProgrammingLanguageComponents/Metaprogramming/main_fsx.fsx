// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no macros. Its facilities are user-defined infix operators, inline functions, computation expressions and
// quotations (code as data: a quoted expression is a syntax tree the program can read and rewrite).
open Microsoft.FSharp.Quotations
open Microsoft.FSharp.Quotations.Patterns

let inline ( ** ) (a: float) (b: float) = System.Math.Pow(a, b)

type Logger() =
    member _.Bind(x: int, f: int -> int) = printfn "bound %d" x; f x
    member _.Return(x: int) = x
let logger = Logger()

// a quotation is data: count its Value and Call nodes by walking the tree
let rec nodes (e: Expr) : string list =
    match e with
    | Value (v, _) -> [ sprintf "value %O" v ]
    | Call (_, m, args) -> sprintf "call %s" m.Name :: (args |> List.collect nodes)
    | _ -> []

printfn "%.1f" (2.0 ** 8.0)
let r = logger { let! a = 3 in let! b = 4 in return a * b }
printfn "%d" r
printfn "%s" (String.concat ", " (nodes <@ 1 + 2 * 3 @>))
