// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

show :: proc(s: string) {
	fmt.print("'")
	for c in transmute([]u8)s {
		switch c {
		case '\t': fmt.print("\\t")
		case '\r': fmt.print("\\r")
		case '\n': fmt.print("\\n")
		case: fmt.printf("%c", c)
		}
	}
	fmt.println("'")
}

main :: proc() {
	s := " \t \r \n String with spaces  \t  \r  \n  "
	show(s)
	show(strings.trim_left_space(s))
	show(strings.trim_right_space(s))
	show(strings.trim_space(s))
}
