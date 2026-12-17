// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Based on the Rosetta Code D solution (GFDL 1.3) (default initialisation to .init; `= void` would leave garbage, so it is not read), adapted to the shared test data. See ATTRIBUTION.md.
// A D variable is never garbage unless declared "= void": a Variant starts as Variant.init, which hasValue reports as empty.
import std.stdio;
import std.variant;

void check(ref Variant name, string which) {
    if (!name.hasValue)
        writeln("name is undefined at ", which, " check");
}

void main() {
    Variant name;
    check(name, "first");

    name = "Chocolate";
    check(name, "second");

    name = Variant.init;
    check(name, "third");

    name = 42;
    check(name, "fourth");

    writeln("Done");
}
