// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#nowarn "25" // FS0025: incomplete pattern matches, silenced for the rest of the file
open System

#if INTERACTIVE
printfn "#if INTERACTIVE: running under F# Interactive (dotnet fsi)"
#else
printfn "#if INTERACTIVE: compiled"
#endif

#if NO_SUCH_SYMBOL
printfn "NO_SUCH_SYMBOL is defined"
#else
printfn "#if NO_SUCH_SYMBOL: not defined, branch skipped"
#endif

let partial (x: int option) =
    match x with
    | Some v -> v

printfn "#nowarn \"25\" partial (Some 5) = %d" (partial (Some 5))

[<Literal>]
let Answer = 42

[<Obsolete("use newAdd")>]
let oldAdd a b = a + b

#nowarn "44" // FS0044: use of an obsolete construct
printfn "[<Obsolete>] oldAdd 2 3 = %d" (oldAdd 2 3)
printfn "[<Literal>] Answer = %d" Answer

[<Struct>]
type Point = { X: int; Y: int }
printfn "[<Struct>] Point is a value type: %b" (typeof<Point>.IsValueType)
