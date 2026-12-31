// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

is_deranged :: proc(w1, w2: string) -> bool {
	for c in 0 ..< len(w1) {
		if w1[c] == w2[c] {
			return false
		}
	}
	return true
}

sorted_key :: proc(word: string) -> string {
	b := transmute([]u8)strings.clone(word)
	slice.sort(b)
	return string(b)
}

main :: proc() {
	data, ok := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if ok != nil {
		os.exit(1)
	}

	anagrams := make(map[string][dynamic]string)
	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		word := strings.trim_space(line)
		if len(word) == 0 {
			continue
		}
		key := sorted_key(word)
		group := anagrams[key]
		append(&group, word)
		anagrams[key] = group
	}

	best1, best2: string
	best_len := 0
	for _, group in anagrams {
		for a in 0 ..< len(group) {
			for b in a + 1 ..< len(group) {
				if len(group[a]) > best_len && is_deranged(group[a], group[b]) {
					best_len = len(group[a])
					best1 = group[a]
					best2 = group[b]
				}
			}
		}
	}

	fmt.println(best1, best2)
}
