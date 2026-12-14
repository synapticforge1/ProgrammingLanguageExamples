// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Rep :: struct {
	key, val: string,
}

// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
rep := [?]Rep{
	{"ch", "χ"}, {"th", "θ"}, {"ps", "ψ"}, {"ph", "φ"}, {"Ch", "Χ"}, {"Th", "Θ"}, {"Ps", "Ψ"}, {"Ph", "Φ"},
	{"ee", "η"}, {"ck", "κ"}, {"rh", "ρ"}, {"kh", "χ"}, {"Kh", "Χ"}, {"oo", "ω"},
	{"a", "α"}, {"b", "β"}, {"c", "κ"}, {"d", "δ"}, {"e", "ε"}, {"f", "φ"}, {"g", "γ"}, {"h", "η"}, {"i", "ι"},
	{"j", "ι"}, {"k", "κ"}, {"l", "λ"}, {"m", "μ"}, {"n", "ν"}, {"o", "ο"}, {"p", "π"}, {"q", "κ"}, {"r", "ρ"},
	{"s", "σ"}, {"t", "τ"}, {"u", "υ"}, {"v", "β"}, {"w", "ω"}, {"x", "ξ"}, {"y", "υ"}, {"z", "ζ"},
	{"D", "Δ"}, {"F", "Φ"}, {"G", "Γ"}, {"J", "Ι"}, {"L", "Λ"}, {"P", "Π"}, {"Q", "Κ"}, {"R", "Ρ"}, {"S", "Σ"},
	{"Y", "Υ"}, {"W", "Ω"}, {"X", "Ξ"}, {"A", "Α"}, {"B", "Β"}, {"C", "Κ"}, {"E", "Ε"}, {"H", "Η"}, {"I", "Ι"},
	{"K", "Κ"}, {"M", "Μ"}, {"N", "Ν"}, {"O", "Ο"}, {"T", "Τ"}, {"U", "Υ"}, {"V", "Β"}, {"Z", "Ζ"},
}

is_letter :: proc(c: u8) -> bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

main :: proc() {
	english := "I was looking at some rhododendrons in my back garden,\n" +
		"dressed in my khaki shorts, when the telephone rang.\n" +
		"As I answered it, I cheerfully glimpsed that the July sun\n" +
		"caused a fragment of black pine wax to ooze on the velvet quilt\n" +
		"laying in my patio."

	sb: strings.Builder
	defer strings.builder_destroy(&sb)
	pos := 0
	outer: for pos < len(english) {
		for r in rep {
			if strings.has_prefix(english[pos:], r.key) {
				// a final s (not followed by a letter) becomes the final sigma
				next_is_letter := pos + 1 < len(english) && is_letter(english[pos + 1])
				if r.key == "s" && !next_is_letter {
					strings.write_string(&sb, "ς")
				} else {
					strings.write_string(&sb, r.val)
				}
				pos += len(r.key)
				continue outer
			}
		}
		strings.write_byte(&sb, english[pos])
		pos += 1
	}
	fmt.println(strings.to_string(sb))
}
