// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let demo (x: 'a) (y: 'a) (z: 'a) =
    printfn "Before: x = %O; y = %O; z = %O" x y z
    let s = List.sort [ x; y; z ]
    printfn "After:  x = %O; y = %O; z = %O" s.[0] s.[1] s.[2]

demo "lions, tigers, and" "bears, oh my!" "(from the \"Wizard of OZ\")"
demo 77444 -12 0
