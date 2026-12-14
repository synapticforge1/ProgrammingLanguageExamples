// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

caesar :: proc(s: string, key: int) -> string {
	b: strings.Builder
	for c in s {
		switch {
		case c >= 'a' && c <= 'z':
			strings.write_rune(&b, rune((int(c) - 'a' + key) % 26 + 'a'))
		case c >= 'A' && c <= 'Z':
			strings.write_rune(&b, rune((int(c) - 'A' + key) % 26 + 'A'))
		case:
			strings.write_rune(&b, c)
		}
	}
	return strings.to_string(b)
}

main :: proc() {
	// The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
	fmt.println(caesar("HI", 2))
	fmt.println(caesar("HI", 20))

	pt := "The quick brown fox jumped over the lazy dogs"
	ct := caesar(pt, 11)
	fmt.println(pt)
	fmt.println(ct)
	fmt.println(caesar(ct, 26 - 11))
}
