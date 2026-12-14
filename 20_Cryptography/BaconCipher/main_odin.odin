// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#+feature dynamic-literals
package main

import "core:fmt"
import "core:strings"

codes := map[rune]string{
	'a' = "AAAAA", 'b' = "AAAAB", 'c' = "AAABA", 'd' = "AAABB", 'e' = "AABAA",
	'f' = "AABAB", 'g' = "AABBA", 'h' = "AABBB", 'i' = "ABAAA", 'j' = "ABAAB",
	'k' = "ABABA", 'l' = "ABABB", 'm' = "ABBAA", 'n' = "ABBAB", 'o' = "ABBBA",
	'p' = "ABBBB", 'q' = "BAAAA", 'r' = "BAAAB", 's' = "BAABA", 't' = "BAABB",
	'u' = "BABAA", 'v' = "BABAB", 'w' = "BABBA", 'x' = "BABBB", 'y' = "BBAAA",
	'z' = "BBAAB", ' ' = "BBBAA", // use ' ' to denote any non-letter
}

bacon_encode :: proc(plain_text: string, message: string) -> string {
	sb: strings.Builder
	pt := strings.to_lower(plain_text)
	for c in pt {
		if c >= 'a' && c <= 'z' {
			strings.write_string(&sb, codes[c])
		} else {
			strings.write_string(&sb, codes[' '])
		}
	}
	et := strings.to_string(sb)
	mg := strings.to_lower(message) // 'A's to be in lower case, 'B's in upper case
	out: strings.Builder
	count := 0
	for c in mg {
		if c >= 'a' && c <= 'z' {
			if et[count] == 'A' {
				strings.write_rune(&out, c)
			} else {
				strings.write_rune(&out, c - 32) // upper case equivalent
			}
			count += 1
			if count == len(et) { break }
		} else {
			strings.write_rune(&out, c)
		}
	}
	return strings.to_string(out)
}

bacon_decode :: proc(message: string) -> string {
	sb: strings.Builder
	for c in message {
		if c >= 'a' && c <= 'z' {
			strings.write_byte(&sb, 'A')
		} else if c >= 'A' && c <= 'Z' {
			strings.write_byte(&sb, 'B')
		}
	}
	et := strings.to_string(sb)
	out: strings.Builder
	for i := 0; i + 5 <= len(et); i += 5 {
		quintet := et[i:i + 5]
		for k, v in codes {
			if v == quintet {
				strings.write_rune(&out, k)
				break
			}
		}
	}
	return strings.to_string(out)
}

main :: proc() {
	plain_text := "the quick brown fox jumps over the lazy dog"
	message := "bacon's cipher is a method of steganography created by francis bacon. " +
		"this task is to implement a program for encryption and decryption of " +
		"plaintext using the simple alphabet of the baconian cipher or some " +
		"other kind of representation of this alphabet (make anything signify anything). " +
		"the baconian alphabet may optionally be extended to encode all lower " +
		"case characters individually and/or adding a few punctuation characters " +
		"such as the space."
	cipher_text := bacon_encode(plain_text, message)
	fmt.printf("Cipher text ->\n%s\n", cipher_text)
	decoded_text := bacon_decode(cipher_text)
	fmt.printf("\nHidden text ->\n%s\n", decoded_text)
}
