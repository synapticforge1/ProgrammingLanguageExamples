// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Interactive session (D54):
//    $ swift repl
//      1> func f(_ a: String, _ b: String, _ sep: String) -> String { return a + sep + sep + b }
//      2> f("Rosetta", "Code", ":")
//    $R0: String = "Rosetta::Code"
// This program runs the same definition and call as a file.

func f(_ a: String, _ b: String, _ sep: String) -> String {
    return a + sep + sep + b
}

print(f("Rosetta", "Code", ":"))
