// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C# in the .NET SDK (Visual Studio's csi is a separate tool; this program does not need it) has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
static string f(string a, string b, string sep) => a + sep + sep + b;

Console.WriteLine(f("Rosetta", "Code", ":"));
