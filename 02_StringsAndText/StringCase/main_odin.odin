// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Transliterated from main_rs.rs (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"
import "core:unicode"

swapcase :: proc(s: string) -> string {
	b := strings.builder_make()
	for r in s {
		strings.write_rune(&b, unicode.is_upper(r) ? unicode.to_lower(r) : unicode.to_upper(r))
	}
	return strings.to_string(b)
}

capitalize :: proc(s: string) -> string {
	b := strings.builder_make()
	first := true
	for r in s {
		strings.write_rune(&b, first ? unicode.to_upper(r) : unicode.to_lower(r))
		first = false
	}
	return strings.to_string(b)
}

// like Python's str.title(): a letter after a non-letter starts a word
title :: proc(s: string) -> string {
	b := strings.builder_make()
	prev_alpha := false
	for r in s {
		a := unicode.is_letter(r)
		if a {
			strings.write_rune(&b, prev_alpha ? unicode.to_lower(r) : unicode.to_upper(r))
		} else {
			strings.write_rune(&b, r)
		}
		prev_alpha = a
	}
	return strings.to_string(b)
}

// like Python's string.capwords(): capitalize each space-separated word
capwords :: proc(s: string) -> string {
	words := strings.split(s, " ")
	for w, i in words {
		words[i] = capitalize(w)
	}
	return strings.join(words, " ")
}

main :: proc() {
	s := "alphaBETA"
	fmt.println(strings.to_upper(s))
	fmt.println(strings.to_lower(s))
	fmt.println(swapcase(s))
	fmt.println(capitalize("fOo bAR"))
	fmt.println(title("fOo bAR"))
	fmt.println(capwords("fOo bAR"))
	fmt.println(title("foo's bar"))
	fmt.println(capwords("foo's bar"))
}
