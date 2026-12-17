// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A compile-time loop over __traits(allMembers) builds a switch on the run-time method name.
import std.stdio;

class Example {
    int foo(int x) { return 42 + x; }
}

void main() {
    auto example = new Example;
    string name = "foo";
    switch (name) {
        static foreach (m; __traits(derivedMembers, Example)) {
            case m:
                writeln(__traits(getMember, example, m)(5));
                return;
        }
        default:
            writeln("No method of that name found!");
    }
}
