// Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

main :: proc() {
	s := "hello"
	s1 := strings.concatenate({s, " world"})
	defer delete(s1)
	fmt.println(s1)

	s2 := strings.concatenate({s, " world"})
	defer delete(s2)
	fmt.println(s2)
}
