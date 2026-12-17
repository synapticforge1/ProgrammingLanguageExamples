// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data (printfn "%s" instead of "%A", which would quote strings). See ATTRIBUTION.md.
open System
type X()=static member F([<ParamArray>] args: Object[]) = args|>Array.iter(printfn "%O")
X.F("Mary", "had", "a", "little", "lamb")
let args : Object[] = [| "Rosetta"; "Code"; "Is"; "Awesome!" |]
X.F(args)
