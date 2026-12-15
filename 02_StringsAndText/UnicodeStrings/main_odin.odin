// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:unicode/utf8"

main :: proc() {
	u := "abcdé"
	last, _ := utf8.decode_last_rune_in_string(u)
	fmt.println(int(last))
}
