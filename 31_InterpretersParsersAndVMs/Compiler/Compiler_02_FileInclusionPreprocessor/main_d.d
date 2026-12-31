// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads args[1] or rsc/input.txt.
import std.file : readText;
import std.regex : regex, replaceAll, Captures;
import std.stdio : stderr, stdout;

void main(string[] args) {
    string input = readText(args.length > 1 ? args[1] : "rsc/input.txt");
    string includefile(Captures!string m) {
        try {
            return m[1] ~ readText(m[2]) ~ m[3];
        } catch (Exception y) {
            stderr.writeln("Warning: ", y.msg);
            return m.hit;
        }
    }
    auto re = regex(`(\s)include\("([^"]+)"\)(\s)`);
    stdout.write(replaceAll!includefile(input, re));
}
