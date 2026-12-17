// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no null for its own types and forbids unassigned bindings; an option holds None for "undefined".
let mutable name : obj option = None

let check which =
    if name.IsNone then printfn "name is undefined at %s check" which

check "first"
name <- Some (box "Chocolate")
check "second"
name <- None
check "third"
name <- Some (box 42)
check "fourth"
printfn "Done"
