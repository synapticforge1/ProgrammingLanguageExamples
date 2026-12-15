// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:unicode/utf8"

main :: proc() {
	strings := [?]string{"Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"}
	for s in strings {
		fmt.printfln("%s: %d bytes, %d characters", s, len(s), utf8.rune_count_in_string(s))
	}
}
