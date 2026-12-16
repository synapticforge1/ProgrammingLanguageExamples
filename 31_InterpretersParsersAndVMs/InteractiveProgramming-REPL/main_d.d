// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
import std.stdio;

string f(string a, string b, string sep)
{
    return a ~ sep ~ sep ~ b;
}

int main()
{
    writeln(f("Rosetta", "Code", ":"));
    return 0;
}
