// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.range, std.algorithm, std.conv,
           std.string, std.regex;

    immutable bars = iota(9601, 9609).map!(i => i.to!dchar).dtext;
    foreach (line; ["0 0 1 1", " 0 1 19 20", " 0 999 4000 4999 7000 7999",
                    "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1", "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 "]) {
        write("\nNumbers: ", line, "\n");
        immutable numbers = line
                            .strip
                            .splitter(r"[\s,]+".regex)
                            .array /**/
                            .to!(real[]);
        immutable mm = numbers.reduce!(min, max);
        writefln("  min: %f; max: %f", mm[]);
        immutable extent = mm[1] - mm[0];
        write("  ");
        numbers.map!(n => bars[min(7, cast(int)((n - mm[0]) / extent * bars.length))]).writeln;
    }
}
