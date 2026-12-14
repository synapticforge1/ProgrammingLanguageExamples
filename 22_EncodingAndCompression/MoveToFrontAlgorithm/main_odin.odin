// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

encode :: proc(s: string) -> []int {
	pad := [26]u8{}
	for i in 0 ..< 26 {
		pad[i] = u8('a' + i)
	}
	seq := make([]int, len(s))
	for i in 0 ..< len(s) {
		c := s[i]
		x := 0
		for pad[x] != c {
			x += 1
		}
		seq[i] = x
		copy(pad[1:], pad[:x])
		pad[0] = c
	}
	return seq
}

decode :: proc(seq: []int) -> string {
	pad := [26]u8{}
	for i in 0 ..< 26 {
		pad[i] = u8('a' + i)
	}
	chars := make([]u8, len(seq))
	for x, i in seq {
		c := pad[x]
		chars[i] = c
		copy(pad[1:], pad[:x])
		pad[0] = c
	}
	return string(chars)
}

main :: proc() {
	for s in ([]string{"broood", "bananaaa", "hiphophiphop"}) {
		enc := encode(s)
		dec := decode(enc)
		sb := strings.builder_make()
		for n, i in enc {
			if i > 0 {
				strings.write_string(&sb, ", ")
			}
			strings.write_int(&sb, n)
		}
		quoted := fmt.tprintf("'%s'", s)
		fmt.printf("%14s encodes to [%s], decodes back to '%s'\n", quoted, strings.to_string(sb), dec)
		assert(dec == s, "Whoops!")
	}
}
