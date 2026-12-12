// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

LETTERS :: 26

is_letter :: proc(c: u8) -> bool {
	return c >= 'a' && c <= 'z'
}

main :: proc() {
	letters := "ndeokgelw"
	central: u8 = 'k'
	data, err := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot open rsc/unixdict.txt")
		return
	}
	max_count: [LETTERS]int
	for i in 0 ..< len(letters) {
		c := letters[i]
		if is_letter(c) {
			max_count[c - 'a'] += 1
		}
	}
	found: [dynamic]string
	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		word := strings.trim_space(line)
		if len(word) < 3 || len(word) > 9 {
			continue
		}
		count: [LETTERS]int
		ok := true
		for i in 0 ..< len(word) {
			c := word[i]
			if !is_letter(c) {
				ok = false
				break
			}
			count[c - 'a'] += 1
			if count[c - 'a'] > max_count[c - 'a'] {
				ok = false
				break
			}
		}
		if ok && count[central - 'a'] > 0 {
			append(&found, word)
		}
	}
	fmt.printf("Found %d words:\n", len(found))
	for w in found {
		fmt.println(w)
	}
}
