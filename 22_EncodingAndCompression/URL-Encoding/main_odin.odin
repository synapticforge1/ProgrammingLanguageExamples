// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

encode :: proc(s: string) -> string {
	hex := "0123456789ABCDEF"
	sb := strings.builder_make()
	for i in 0 ..< len(s) {
		c := s[i]
		alnum := (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')
		if alnum {
			strings.write_byte(&sb, c)
		} else {
			strings.write_byte(&sb, '%')
			strings.write_byte(&sb, hex[c >> 4])
			strings.write_byte(&sb, hex[c & 15])
		}
	}
	return strings.to_string(sb)
}

main :: proc() {
	fmt.println(encode("http://foo bar/"))
	fmt.println(encode("Hello, World! ~-._*'()+ é€"))
}
