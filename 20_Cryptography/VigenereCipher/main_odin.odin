// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// Letters of s upper-cased; every other character is discarded.
upper_only :: proc(s: string) -> []u8 {
	u := make([dynamic]u8, 0, len(s))
	for i := 0; i < len(s); i += 1 {
		c := s[i]
		if c >= 'A' && c <= 'Z' {
			append(&u, c)
		} else if c >= 'a' && c <= 'z' {
			append(&u, c - 32)
		}
	}
	return u[:]
}

encipher :: proc(key: string, pt: string) -> string {
	ct := upper_only(pt)
	for c, i in ct {
		ct[i] = 'A' + (c - 'A' + key[i % len(key)] - 'A') % 26
	}
	return string(ct)
}

decipher :: proc(key: string, ct: string) -> string {
	pt := make([]u8, len(ct))
	for i in 0 ..< len(pt) {
		c := ct[i]
		pt[i] = 'A' + (c - key[i % len(key)] + 26) % 26
	}
	return string(pt)
}

main :: proc() {
	key := "VIGENERECIPHER"
	text := "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!"
	enc := encipher(key, text)
	dec := decipher(key, enc)
	fmt.println(text)
	fmt.println("Encrypted:", enc)
	fmt.println("Decrypted:", dec)
}
