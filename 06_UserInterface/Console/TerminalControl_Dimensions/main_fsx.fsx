// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let columns, rows =
    if System.Console.IsOutputRedirected then 80, 25 // fallback when stdout is not a console (D65)
    else System.Console.WindowWidth, System.Console.WindowHeight

printfn "(%d, %d)" columns rows
