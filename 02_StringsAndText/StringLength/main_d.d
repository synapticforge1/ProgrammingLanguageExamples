// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.range : walkLength;

int main()
{
    foreach (s; ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"])
        writefln("%s: %d bytes, %d characters", s, s.length, s.walkLength);
    return 0;
}
