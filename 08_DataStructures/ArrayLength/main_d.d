// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

int main()
{
    auto array = ["foo", "bar", "baz", "biff"];
    writeln("the array has ", array.length, " elements");
    return 0;
}
