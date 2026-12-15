// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

SEPARATOR :: '|'
ESCAPE :: '^'
STRING :: "one^|uno||three^^^^|four^^^|^cuatro|"

tokenize :: proc(s: string) -> [dynamic]string {
	tokens: [dynamic]string
	token := strings.builder_make()
	chars: [dynamic]rune
	for r in s {
		append(&chars, r)
	}
	i := 0
	for i < len(chars) {
		ch := chars[i]
		i += 1
		if ch == SEPARATOR {
			append(&tokens, strings.clone(strings.to_string(token)))
			strings.builder_reset(&token)
		} else if ch == ESCAPE {
			if i < len(chars) {
				strings.write_rune(&token, chars[i])
				i += 1
			}
		} else {
			strings.write_rune(&token, ch)
		}
	}
	append(&tokens, strings.clone(strings.to_string(token)))
	return tokens
}

main :: proc() {
	tokens := tokenize(STRING)
	fmt.print("[")
	for t, i in tokens {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.printf("'%s'", t)
	}
	fmt.println("]")
}
