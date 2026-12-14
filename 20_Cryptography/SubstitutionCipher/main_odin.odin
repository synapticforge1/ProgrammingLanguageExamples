// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

PRINTABLE := "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c"

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
minstd_shuffle :: proc(chars: []u8) {
	state: u64 = 1
	for i := len(chars) - 1; i > 0; i -= 1 {
		state = state * 48271 % 2147483647
		j := int(state % u64(i + 1))
		chars[i], chars[j] = chars[j], chars[i]
	}
}

index_of :: proc(s: string, c: u8) -> int {
	for i in 0 ..< len(s) {
		if s[i] == c {
			return i
		}
	}
	return -1
}

encode :: proc(plaintext: string, key: string, out: []u8) {
	for i in 0 ..< len(plaintext) {
		out[i] = key[index_of(PRINTABLE, plaintext[i])]
	}
}

decode :: proc(ciphertext: string, key: string, out: []u8) {
	for i in 0 ..< len(ciphertext) {
		out[i] = PRINTABLE[index_of(key, ciphertext[i])]
	}
}

main :: proc() {
	example_key: [100]u8
	for i in 0 ..< len(PRINTABLE) {
		example_key[i] = PRINTABLE[i]
	}
	minstd_shuffle(example_key[:])
	key := string(example_key[:])

	original := "A simple example."
	encoded_buf: [17]u8
	decoded_buf: [17]u8
	encode(original, key, encoded_buf[:])
	encoded := string(encoded_buf[:])
	decode(encoded, key, decoded_buf[:])
	decoded := string(decoded_buf[:])

	fmt.print("The original is: ", original, "\n", sep = "")
	fmt.print("Encoding it with the key: ", key, "\n", sep = "")
	fmt.print("Gives: ", encoded, "\n", sep = "")
	fmt.print("Decoding it by the same key gives: ", decoded, "\n", sep = "")
}
