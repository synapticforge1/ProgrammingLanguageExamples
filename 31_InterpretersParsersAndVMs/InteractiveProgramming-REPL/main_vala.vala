// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
string f(string a, string b, string sep) {
    return a + sep + sep + b;
}

void main() {
    print("%s\n", f("Rosetta", "Code", ":"));
}
