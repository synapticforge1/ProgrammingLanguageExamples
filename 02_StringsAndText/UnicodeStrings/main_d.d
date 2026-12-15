// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code D solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
import std.stdio;

void main()
{
    dstring u = "abcdé"d; // UTF-32: one dchar per code point
    writeln(cast(uint) u[$ - 1]);
}
