// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Interactive session (D54):
//    $ dotnet fsi
//    > let f a b sep = a + sep + sep + b;;
//    val f: a: string -> b: string -> sep: string -> string
//    > f "Rosetta" "Code" ":";;
//    val it: string = "Rosetta::Code"
// This program runs the same definition and call as a file.

let f (a: string) (b: string) (sep: string) = a + sep + sep + b

printfn "%s" (f "Rosetta" "Code" ":")
