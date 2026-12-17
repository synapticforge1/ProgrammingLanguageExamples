// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no F# solution). F# shadows a name with a new let; the global x lives in a module (Globals.x) so a shadowed one can still be named. Task text: GFDL 1.3. See ATTRIBUTION.md.
module Globals =
    let x = "From global scope"

let outerfunc () =
    let x = "From scope at outerfunc"

    let scopedLocal () =
        let x = "scope local"
        "scoped_local scope gives x = " + x
    printfn "%s" (scopedLocal ())

    let scopedNonlocal () = "scoped_nonlocal scope gives x = " + x
    printfn "%s" (scopedNonlocal ())

    let scopedGlobal () = "scoped_global scope gives x = " + Globals.x
    printfn "%s" (scopedGlobal ())

    let scopedNotdefinedlocally () = "scoped_notdefinedlocally scope gives x = " + x
    printfn "%s" (scopedNotdefinedlocally ())

outerfunc ()
