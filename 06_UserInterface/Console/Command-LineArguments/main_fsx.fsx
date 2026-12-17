// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let args = fsi.CommandLineArgs |> Array.skip 1
args |> Array.iteri (fun i a -> printfn "argument #%d is %s" i a)
