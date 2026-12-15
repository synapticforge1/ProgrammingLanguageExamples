// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

wrap :: proc(text: string, line_width: int) -> string {
	words, _ := strings.split(text, " ")
	sb := strings.builder_make()
	strings.write_string(&sb, words[0])
	space_left := line_width - len(words[0])
	for word in words[1:] {
		if len(word) + 1 > space_left {
			strings.write_string(&sb, "\n")
			strings.write_string(&sb, word)
			space_left = line_width - len(word)
		} else {
			strings.write_string(&sb, " ")
			strings.write_string(&sb, word)
			space_left -= 1 + len(word)
		}
	}
	return strings.to_string(sb)
}

main :: proc() {
	txt := "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour."
	fmt.println(wrap(txt, 75))
	fmt.println()
	fmt.println(wrap(txt, 45))
	fmt.println()
	fmt.println(wrap(txt, 85))
}
