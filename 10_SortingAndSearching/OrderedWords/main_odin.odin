// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

is_ordered_word :: proc(word: string) -> bool {
	for i in 0 ..< len(word) - 1 {
		if word[i] > word[i + 1] {
			return false
		}
	}
	return true
}

main :: proc() {
	data, ok := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if ok != nil {
		os.exit(1)
	}

	words: [dynamic]string
	max_len := 0

	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		word := strings.trim_space(line)
		if len(word) == 0 {
			continue
		}
		if len(word) > max_len && is_ordered_word(word) {
			max_len = len(word)
			clear(&words)
			append(&words, word)
		} else if len(word) == max_len && is_ordered_word(word) {
			append(&words, word)
		}
	}

	for w in words {
		fmt.println(w)
	}
}
