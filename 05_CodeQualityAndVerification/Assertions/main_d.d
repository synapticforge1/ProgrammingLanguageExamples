// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.exception: enforce;
import std.stdio;

int foo(in bool condition) pure nothrow
in {
    // Assertions are used in contract programming.
    assert(condition);
} out(result) {
    assert(result > 0);
} do {
    if (condition)
        return 42;

    // assert(false) is never stripped from the code, it generates an
    // error in debug builds, and it becomes a HALT instruction in
    // -release mode.
    assert(false, "This can't happen.");
}

void main() {
    int x = foo(true);

    // A regular assertion, it throws an error.
    // Use -release to disable it.
    assert(x == 42, "x is not 42");

    // This throws an exception and it can't be disabled.
    enforce(x == 42, "x is not 42");

    writeln("Assertion passed: the value is 42");
}
