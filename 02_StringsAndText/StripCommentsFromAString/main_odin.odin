// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

remove_comments :: proc(line: string, sep: string) -> string {
	result := line
	for s in sep {
		i := strings.index_rune(result, s)
		if i >= 0 {
			result = result[:i]
		}
	}
	return strings.trim_space(result)
}

main :: proc() {
	fmt.println(remove_comments("apples ; pears # and bananas", ";#"))
	fmt.println(remove_comments("apples ; pears # and bananas", "!"))
}
