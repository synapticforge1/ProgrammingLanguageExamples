// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D reflection: __traits(getLocation, f) gives the file, line and column where f is defined (at compile time).
import std.stdio;
import std.path : baseName;

void someFunc() {
    writeln("someFunc called");
}

void main() {
    enum loc = __traits(getLocation, someFunc);
    writeln("Name of function : ", __traits(identifier, someFunc));
    writeln("Name of file     : ", baseName(loc[0]));
    writeln("Line number      : ", loc[1]);
}
