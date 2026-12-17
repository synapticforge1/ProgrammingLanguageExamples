// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_rs.rs (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

struct Padded { byte c; int i; }
struct Packed { align(1): byte c; int i; }

// pragma(msg, ...) prints at compile time (on the compiler's output, not the program's).
pragma(msg, "pragma(msg): compiling main_d.d");

pragma(inline, true)
int add(int a, int b) { return a + b; }

pragma(inline, false)
int sub(int a, int b) { return a - b; }

extern(C) pragma(mangle, "my_mangled_name")
int mangled() { return 42; }

version (all)
    enum versionAll = "version(all) branch compiled";
else
    enum versionAll = "version(all) branch skipped";

version (none)
    enum versionNone = "version(none) branch compiled";
else
    enum versionNone = "version(none) branch skipped";

void main()
{
    writeln("Padded.sizeof = ", Padded.sizeof);
    writeln("align(1): Packed.sizeof = ", Packed.sizeof);
    writeln("pragma(inline, true) add(2, 3) = ", add(2, 3));
    writeln("pragma(inline, false) sub(5, 3) = ", sub(5, 3));
    writeln("pragma(mangle) mangled() = ", mangled());
    writeln(versionAll);
    writeln(versionNone);
    debug writeln("debug statement compiled");
    else writeln("debug statement not compiled (no -debug)");
}
