// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for today's Phobos and the shared test data: new driver and output, pre-transforms for features 6-9 (the RC D code covers features 1-5 and the article rule only). See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.array, std.conv,
    std.ascii, std.range, std.typecons;

// transform applied to a string before the RC natural-sort preprocessing
alias Transform = string function(string);

string[] naturalSort(string[] arr, Transform pre) {
    static struct Part {
        string s;

        int opCmp(const ref Part other) const pure {
            return (s[0].isDigit && other.s[0].isDigit) ?
                cmp([s.to!ulong], [other.s.to!ulong]) :
                cmp(s, other.s);
        }
    }

    auto mapper = (string txt) {
        auto r = (pre is null ? txt : pre(txt))
                 .strip
                 .tr(whitespace, " ", "s")
                 .toLower
                 .chunkBy!isDigit
                 .map!(p => Part(p[1].text)) // chunkBy yields (key, group) tuples now
                 .array;
        return r;
    };

    return arr.schwartzSort!mapper.release;
}

// features 6-9 (not in the RC D code)
string title(string s) {
    const l = s.toLower;
    foreach (p; ["the ", "an ", "a "])
        if (l.startsWith(p)) return s[p.length .. $];
    return s;
}

string replaceAll(string s, const string[] pairs) {
    for (size_t i = 0; i < pairs.length; i += 2)
        s = s.replace(pairs[i], pairs[i + 1]);
    return s;
}

string accents(string s) {
    return s.replaceAll([
        "À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C",
        "È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I",
        "Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O",
        "Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y",
        "à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c",
        "è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i",
        "ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o",
        "ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y"]);
}

string ligatures(string s) {
    return s.replaceAll(["Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe"]);
}

string replacements(string s) {
    return s.replaceAll(["ß", "ss", "ſ", "s", "ʒ", "s"]);
}

// show whitespace controls as escapes
string show(string s) {
    return s.replaceAll(["\t", "\\t", "\n", "\\n", "\x0b", "\\u000b", "\x0c", "\\u000c", "\r", "\\r"]);
}

struct Test {
    string[] list;
    Transform pre;
    bool disp;
}

void main() {
    auto tests = [
        Test(["ignore leading spaces: 2-2", " ignore leading spaces: 2-1",
              "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"], null, false),
        Test(["ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1",
              "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"], null, false),
        Test(["Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\x0cspaces: 3-1",
              "Equiv.\x0bspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"], null, true),
        Test(["cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1",
              "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"], null, false),
        Test(["foo100bar99baz0.txt", "foo100bar10baz0.txt",
              "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"], null, false),
        Test(["The Wind in the Willows", "The 40th step more",
              "The 39 steps", "Wanda"], &title, false),
        Test(["Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1",
              "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"], &accents, false),
        Test(["Ĳ ligatured ij", "no ligature"], &ligatures, false),
        Test(["Start with an ʒ: 2-2", "Start with an ſ: 2-1",
              "Start with an ß: 2+0", "Start with an s: 2+1"], &replacements, false),
    ];

    writeln("The 9 string lists, sorted 'naturally':\n");
    foreach (i, test; tests) {
        if (i > 0) writeln();
        auto l = test.list.dup;
        foreach (s; l.naturalSort(test.pre))
            writeln("'", test.disp ? s.show : s, "'");
    }
}
