// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

stripped :: proc(s: string, ext: bool) -> string {
	sb := strings.builder_make()
	for r in s {
		if 31 < r && (r != 127 if ext == false else r < 127) {
			strings.write_rune(&sb, r)
		}
	}
	return strings.to_string(sb)
}

main :: proc() {
	s := "\b" + "a\x00b\n\rc\fd\u00c3"
	fmt.println(stripped(s, false))
	fmt.println(stripped(s, true))
}
