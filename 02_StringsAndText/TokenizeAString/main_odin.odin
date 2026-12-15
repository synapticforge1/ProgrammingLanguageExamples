// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

main :: proc() {
	s := "Hello,How,Are,You,Today"
	tokens, _ := strings.split(s, ",")
	defer delete(tokens)
	joined, _ := strings.join(tokens, ".")
	defer delete(joined)
	fmt.println(joined)
}
