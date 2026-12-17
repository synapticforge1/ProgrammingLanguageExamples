// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_cs.cs (Rosetta Code has no F# solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Uses .NET reflection to invoke the method by its run-time name.
type Example() =
    member this.foo(x: int) : int = 42 + x

let example = Example()
let name = "foo"
let result = example.GetType().GetMethod(name).Invoke(example, [| box 5 |]) :?> int
printfn "%d" result
