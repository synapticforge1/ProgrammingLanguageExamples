// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

hexval :: proc(c: u8) -> int {
	switch c {
	case '0'..='9': return int(c - '0')
	case 'a'..='f': return int(c - 'a') + 10
	case 'A'..='F': return int(c - 'A') + 10
	}
	return -1
}

decode :: proc(s: string) -> (string, bool) {
	sb := strings.builder_make()
	i := 0
	for i < len(s) {
		c := s[i]
		if c == '+' {
			c = ' '
		} else if c == '%' {
			if i + 2 >= len(s) do return "", false
			h := hexval(s[i + 1])
			l := hexval(s[i + 2])
			if h < 0 || l < 0 do return "", false
			c = u8(h * 16 + l)
			i += 2
		}
		strings.write_byte(&sb, c)
		i += 1
	}
	return strings.to_string(sb), true
}

main :: proc() {
	urls := [3]string{"http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"}
	for url in urls {
		decoded, ok := decode(url)
		fmt.println(ok ? decoded : "bad string")
	}
}
