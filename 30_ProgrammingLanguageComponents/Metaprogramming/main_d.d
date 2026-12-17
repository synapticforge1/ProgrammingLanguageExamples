// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to print the effect of the mixin. See ATTRIBUTION.md.
import std.stdio;

enum GenStruct(string name, string fieldName) =
    "struct " ~ name ~ "{ int " ~ fieldName ~ "; }";

// Equivalent to:  struct Foo { int bar; }
mixin(GenStruct!("Foo", "bar"));

// The generating string is built at compile time too (CTFE), here a function body generated from a list of names.
string makeGetters(string[] names) {
    string s;
    foreach (n; names) s ~= "int get_" ~ n ~ "() { return " ~ n ~ "; }\n";
    return s;
}
struct Point { int x = 3; int y = 4; mixin(makeGetters(["x", "y"])); }

void main() {
    writeln(GenStruct!("Foo", "bar"));
    Foo f;
    f.bar = 10;
    writeln("f.bar = ", f.bar);
    Point p;
    writeln("get_x + get_y = ", p.get_x + p.get_y);
}
