// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.file : readText;
import std.string : lineSplitter, strip;

bool isLetter(char c) { return c >= 'a' && c <= 'z'; }

// Collects the words of the dictionary that fit the wheel (3 to 9 letters, with the central letter).
string[] wordWheel(string letters, char central, string dict) {
    string[] found;
    int[26] maxCount;
    foreach (c; letters)
        if (isLetter(c))
            ++maxCount[c - 'a'];
    foreach (line; dict.lineSplitter) {
        auto word = line.strip;
        if (word.length < 3 || word.length > 9)
            continue;
        int[26] count;
        bool ok = true;
        foreach (c; word) {
            if (!isLetter(c) || ++count[c - 'a'] > maxCount[c - 'a']) {
                ok = false;
                break;
            }
        }
        if (ok && count[central - 'a'] > 0)
            found ~= word.idup;
    }
    return found;
}

void main() {
    auto found = wordWheel("ndeokgelw", 'k', readText("rsc/unixdict.txt"));
    writefln("Found %d words:", found.length);
    foreach (w; found)
        writeln(w);
}
