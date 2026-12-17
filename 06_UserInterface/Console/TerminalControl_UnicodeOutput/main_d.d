// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
import std.stdio;
import std.process : environment;
import std.string : toUpper, indexOf;

void main()
{
    string loc = "";
    foreach (name; ["LC_ALL", "LC_CTYPE", "LANG"])
    {
        auto v = environment.get(name, "");
        if (v.length > 0) { loc = v; break; }
    }
    if (loc.toUpper.indexOf("UTF") < 0)
        stderr.writeln("Unicode support is not announced by the locale.");
    stdout.rawWrite("\u25b3\n");
}
