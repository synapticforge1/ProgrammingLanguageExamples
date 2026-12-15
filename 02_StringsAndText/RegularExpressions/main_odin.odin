// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:text/regex"

main :: proc() {
	str := "This is a string"

	end_re, _ := regex.create("string$")
	defer regex.destroy(end_re)
	if _, ok := regex.match(end_re, str); ok {
		fmt.println("Ends with string.")
	}

	a_re, _ := regex.create(" a ")
	defer regex.destroy(a_re)
	if cap, ok := regex.match(a_re, str); ok {
		pos := cap.pos[0]
		fmt.printf("%s another %s\n", str[:pos[0]], str[pos[1]:])
	} else {
		fmt.println(str)
	}
}
