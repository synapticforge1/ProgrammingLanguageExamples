// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.string, std.range, std.algorithm, std.ascii, std.file;

    immutable src = "rsc/unixdict.txt";
    const all = src.readText.toLower.split;
    const words = all.filter!(w => w.all!isAlpha).array;

    immutable table = makeTrans("abcdefghijklmnopqrstuvwxyz",
                                "22233344455566677778889999");

    string[][string] dials;
    bool[string] inDict;
    foreach (const word; words) {
        dials[word.translate(table)] ~= word;
        inDict[word] = true;
    }

    auto textonyms = dials.byPair.filter!(p => p[1].length > 1).array;
    size_t most = dials.byValue.map!(v => v.length).maxElement;

    writefln("Read %d words from '%s'", all.length, src);
    writefln("\nThere are %d words in %s which can be represented by the Textonyms mapping.", words.length, src);
    writefln("They require %d digit combinations to represent them.", dials.length);
    writefln("%d digit combinations represent Textonyms.", textonyms.length);
    writefln("\nThe numbers mapping to the most words map to %d words each:", most);
    foreach (key; dials.keys.sort())
        if (dials[key].length == most)
            writefln("  %s maps to: %-(%s, %)", key, dials[key]);

    // Interactive conversions: fixed moves instead of stdin, so the output is deterministic
    foreach (move; ["269", "paw", "home", "12", "9999999999", ""]) {
        writefln("\nType a number or a word to get the translation and textonyms: %s", move);
        if (move.empty) {
            writeln("Thank you");
            break;
        }
        if (move.all!(c => c >= '2' && c <= '9')) {
            if (auto p = move in dials)
                writefln("  Number %s has the following textonyms in the dictionary: %-(%s, %)", move, *p);
            else
                writefln("  Number %s has no textonyms in the dictionary.", move);
        } else if (move.all!isLower) {
            immutable num = move.translate(table);
            auto p = num in dials;
            writefln("  Word %s is%s in the dictionary and is number %s with textonyms: %-(%s, %)",
                     move, (move in inDict) ? "" : "n't", num, p ? *p : []);
        } else {
            writefln("  I don't understand '%s'", move);
        }
    }
}
