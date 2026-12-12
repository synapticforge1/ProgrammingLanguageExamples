// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot open rsc/unixdict.txt")
		return
	}
	m := make(map[string][dynamic]string)
	order: [dynamic]string // keys in first-seen order, so the output is deterministic
	ma := 0
	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		word := strings.trim_space(line)
		if len(word) == 0 {
			continue
		}
		bs := transmute([]u8)strings.clone(word)
		slice.sort(bs)
		k := string(bs)
		if k not_in m {
			append(&order, k)
			m[k] = make([dynamic]string)
		}
		group := &m[k]
		append(group, word)
		if len(group) > ma {
			ma = len(group)
		}
	}
	for k in order {
		a := m[k]
		if len(a) == ma {
			fmt.print("[")
			for w, i in a {
				if i > 0 {
					fmt.print(", ")
				}
				fmt.printf("'%s'", w)
			}
			fmt.println("]")
		}
	}
}
