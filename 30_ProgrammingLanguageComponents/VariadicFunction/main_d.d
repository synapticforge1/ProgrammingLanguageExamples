// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

void printAll(TyArgs...)(TyArgs args) {
    foreach (el; args)
        el.writeln;
}

// Typesafe variadic function for dynamic array: it also accepts a runtime array
void printStrings(string[] items...) {
    foreach (el; items)
        el.writeln;
}

void main() {
    printAll("Mary", "had", "a", "little", "lamb");
    auto args = ["Rosetta", "Code", "Is", "Awesome!"];
    printStrings(args);
}
