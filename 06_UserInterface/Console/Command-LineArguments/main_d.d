// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main(in string[] args) {
    import std.stdio;

    foreach (immutable i, arg; args[1 .. $])
        writefln("argument #%d is %s", i, arg);
}
