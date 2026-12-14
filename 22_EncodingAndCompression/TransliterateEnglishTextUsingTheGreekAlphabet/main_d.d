// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.regex : regex, replaceAll, Captures;
import std.stdio : writeln;

void main()
{
    // Two-letter keys come first so "ch" is matched before "c" (same order as main_py.py).
    immutable string[2][] replacements = [
        ["ch", "χ"], ["th", "θ"], ["ps", "ψ"], ["ph", "φ"], ["Ch", "Χ"], ["Th", "Θ"], ["Ps", "Ψ"], ["Ph", "Φ"],
        ["ee", "η"], ["ck", "κ"], ["rh", "ρ"], ["kh", "χ"], ["Kh", "Χ"], ["oo", "ω"],
        ["a", "α"], ["b", "β"], ["c", "κ"], ["d", "δ"], ["e", "ε"], ["f", "φ"], ["g", "γ"], ["h", "η"], ["i", "ι"],
        ["j", "ι"], ["k", "κ"], ["l", "λ"], ["m", "μ"], ["n", "ν"], ["o", "ο"], ["p", "π"], ["q", "κ"], ["r", "ρ"],
        ["s", "σ"], ["t", "τ"], ["u", "υ"], ["v", "β"], ["w", "ω"], ["x", "ξ"], ["y", "υ"], ["z", "ζ"],
        ["D", "Δ"], ["F", "Φ"], ["G", "Γ"], ["J", "Ι"], ["L", "Λ"], ["P", "Π"], ["Q", "Κ"], ["R", "Ρ"], ["S", "Σ"],
        ["Y", "Υ"], ["W", "Ω"], ["X", "Ξ"], ["A", "Α"], ["B", "Β"], ["C", "Κ"], ["E", "Ε"], ["H", "Η"], ["I", "Ι"],
        ["K", "Κ"], ["M", "Μ"], ["N", "Ν"], ["O", "Ο"], ["T", "Τ"], ["U", "Υ"], ["V", "Β"], ["Z", "Ζ"],
    ];

    string[string] table;
    string pat;
    foreach (r; replacements)
    {
        table[r[0]] = r[1];
        pat ~= (pat.length ? "|" : "") ~ r[0];
    }

    immutable english = "I was looking at some rhododendrons in my back garden,\n"
        ~ "dressed in my khaki shorts, when the telephone rang.\n"
        ~ "As I answered it, I cheerfully glimpsed that the July sun\n"
        ~ "caused a fragment of black pine wax to ooze on the velvet quilt\n"
        ~ "laying in my patio.";

    auto greek = english.replaceAll!(m => table[m.hit])(regex(pat));
    greek = greek.replaceAll(regex("σ(?![\\p{L}])"), "ς");
    writeln(greek);
}
