// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Rep {
    public string key;
    public string val;
}

// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
const Rep[] REP = {
    { "ch", "χ" }, { "th", "θ" }, { "ps", "ψ" }, { "ph", "φ" }, { "Ch", "Χ" }, { "Th", "Θ" }, { "Ps", "Ψ" }, { "Ph", "Φ" },
    { "ee", "η" }, { "ck", "κ" }, { "rh", "ρ" }, { "kh", "χ" }, { "Kh", "Χ" }, { "oo", "ω" },
    { "a", "α" }, { "b", "β" }, { "c", "κ" }, { "d", "δ" }, { "e", "ε" }, { "f", "φ" }, { "g", "γ" }, { "h", "η" }, { "i", "ι" },
    { "j", "ι" }, { "k", "κ" }, { "l", "λ" }, { "m", "μ" }, { "n", "ν" }, { "o", "ο" }, { "p", "π" }, { "q", "κ" }, { "r", "ρ" },
    { "s", "σ" }, { "t", "τ" }, { "u", "υ" }, { "v", "β" }, { "w", "ω" }, { "x", "ξ" }, { "y", "υ" }, { "z", "ζ" },
    { "D", "Δ" }, { "F", "Φ" }, { "G", "Γ" }, { "J", "Ι" }, { "L", "Λ" }, { "P", "Π" }, { "Q", "Κ" }, { "R", "Ρ" }, { "S", "Σ" },
    { "Y", "Υ" }, { "W", "Ω" }, { "X", "Ξ" }, { "A", "Α" }, { "B", "Β" }, { "C", "Κ" }, { "E", "Ε" }, { "H", "Η" }, { "I", "Ι" },
    { "K", "Κ" }, { "M", "Μ" }, { "N", "Ν" }, { "O", "Ο" }, { "T", "Τ" }, { "U", "Υ" }, { "V", "Β" }, { "Z", "Ζ" }
};

bool is_letter (char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

void main () {
    string english = "I was looking at some rhododendrons in my back garden,\n" +
                     "dressed in my khaki shorts, when the telephone rang.\n" +
                     "As I answered it, I cheerfully glimpsed that the July sun\n" +
                     "caused a fragment of black pine wax to ooze on the velvet quilt\n" +
                     "laying in my patio.";
    var sb = new StringBuilder ();
    int pos = 0;
    while (pos < english.length) {
        bool hit = false;
        foreach (unowned Rep r in REP) {
            if (english.substring (pos).has_prefix (r.key)) {
                // a final s (not followed by a letter) becomes the final sigma
                bool next_is_letter = pos + 1 < english.length && is_letter (english[pos + 1]);
                if (r.key == "s" && !next_is_letter) {
                    sb.append ("ς");
                } else {
                    sb.append (r.val);
                }
                pos += r.key.length;
                hit = true;
                break;
            }
        }
        if (!hit) {
            sb.append_c (english[pos]);
            pos++;
        }
    }
    print ("%s\n", sb.str);
}
