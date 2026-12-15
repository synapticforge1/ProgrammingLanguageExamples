// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.file : readText;
import std.stdio : writeln;
import std.string : indexOf, replace, split;

void main() {
    string rawText = readText("rsc/Traceback.txt").replace("\r\n", "\n");
    foreach (p; rawText.split("\n\n")) {
        if (p.indexOf("SystemError") != -1) {
            auto index = p.indexOf("Traceback (most recent call last):");
            if (index != -1) {
                writeln(p[index .. $]);
                writeln("----------------");
            }
        }
    }
}
