// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
static const char *rep[][2] = {
    {"ch", "χ"}, {"th", "θ"}, {"ps", "ψ"}, {"ph", "φ"}, {"Ch", "Χ"}, {"Th", "Θ"}, {"Ps", "Ψ"}, {"Ph", "Φ"},
    {"ee", "η"}, {"ck", "κ"}, {"rh", "ρ"}, {"kh", "χ"}, {"Kh", "Χ"}, {"oo", "ω"},
    {"a", "α"}, {"b", "β"}, {"c", "κ"}, {"d", "δ"}, {"e", "ε"}, {"f", "φ"}, {"g", "γ"}, {"h", "η"}, {"i", "ι"},
    {"j", "ι"}, {"k", "κ"}, {"l", "λ"}, {"m", "μ"}, {"n", "ν"}, {"o", "ο"}, {"p", "π"}, {"q", "κ"}, {"r", "ρ"},
    {"s", "σ"}, {"t", "τ"}, {"u", "υ"}, {"v", "β"}, {"w", "ω"}, {"x", "ξ"}, {"y", "υ"}, {"z", "ζ"},
    {"D", "Δ"}, {"F", "Φ"}, {"G", "Γ"}, {"J", "Ι"}, {"L", "Λ"}, {"P", "Π"}, {"Q", "Κ"}, {"R", "Ρ"}, {"S", "Σ"},
    {"Y", "Υ"}, {"W", "Ω"}, {"X", "Ξ"}, {"A", "Α"}, {"B", "Β"}, {"C", "Κ"}, {"E", "Ε"}, {"H", "Η"}, {"I", "Ι"},
    {"K", "Κ"}, {"M", "Μ"}, {"N", "Ν"}, {"O", "Ο"}, {"T", "Τ"}, {"U", "Υ"}, {"V", "Β"}, {"Z", "Ζ"},
};

static int is_letter(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }

int main(void) {
    const char *english =
        "I was looking at some rhododendrons in my back garden,\n"
        "dressed in my khaki shorts, when the telephone rang.\n"
        "As I answered it, I cheerfully glimpsed that the July sun\n"
        "caused a fragment of black pine wax to ooze on the velvet quilt\n"
        "laying in my patio.";
    char out[1024] = "";
    size_t n = sizeof rep / sizeof rep[0];
    for (const char *p = english; *p;) {
        int hit = 0;
        for (size_t i = 0; i < n; i++) {
            size_t len = strlen(rep[i][0]);
            if (strncmp(p, rep[i][0], len) == 0) {
                // a final s (not followed by a letter) becomes the final sigma
                if (len == 1 && *p == 's' && !is_letter(p[1])) strcat(out, "ς");
                else strcat(out, rep[i][1]);
                p += len;
                hit = 1;
                break;
            }
        }
        if (!hit) strncat(out, p++, 1);
    }
    puts(out);
    return 0;
}
