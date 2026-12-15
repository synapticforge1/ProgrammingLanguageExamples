// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

main :: proc() {
	sb: strings.Builder
	strings.builder_init(&sb)
	defer strings.builder_destroy(&sb)
	strings.write_string(&sb, "12345678")
	strings.write_string(&sb, "9!")
	fmt.println(strings.to_string(sb))
}
