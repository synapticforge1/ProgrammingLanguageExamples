// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Rule :: struct {
	ch:  u8,
	n:   int,
	rep: u8,
}

// replacement for the nth occurrence (1-based) of a character
rules := [?]Rule{
	{'a', 1, 'A'},
	{'a', 2, 'B'},
	{'a', 4, 'C'},
	{'a', 5, 'D'},
	{'b', 1, 'E'},
	{'r', 2, 'F'},
}

tr_string :: proc(old: string, out: []u8) {
	seen: [256]int
	for k in 0 ..< len(old) {
		c := old[k]
		seen[c] += 1
		i := seen[c]
		out[k] = c
		for r in rules {
			if r.ch == c && r.n == i {
				out[k] = r.rep
			}
		}
	}
}

main :: proc() {
	old := "abracadabra"
	out: [11]u8
	tr_string(old, out[:])
	fmt.printfln("%s -> %s", old, string(out[:]))
}
