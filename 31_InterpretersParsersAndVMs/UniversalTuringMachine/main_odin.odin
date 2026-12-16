// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Rule :: struct {
	state: string,
	read:  u8,
	write: u8,
	dir:   u8,
	next:  string,
}

// The tape is a window of cells with the head starting in the middle; lo..hi is the part visited so far.
run_utm :: proc(halt, start: string, blank: u8, input: string, rules: []Rule) {
	tape: [512]u8
	for i in 0 ..< len(tape) {
		tape[i] = blank
	}
	lo, hi, pos := 256, 256, 256
	for i in 0 ..< len(input) {
		tape[256 + i] = input[i]
		hi = 256 + i
	}
	st := start
	for {
		fmt.printf("%s \t ", st)
		for i in lo ..= hi {
			if i == pos {
				fmt.printf("[%c] ", tape[i])
			} else {
				fmt.printf("%c ", tape[i])
			}
		}
		fmt.println()

		if st == halt {
			break
		}
		found := -1
		for rule, k in rules {
			if rule.state == st && rule.read == tape[pos] {
				found = k
				break
			}
		}
		if found < 0 {
			break
		}
		rule := rules[found]

		tape[pos] = rule.write
		if rule.dir == 'L' {
			pos -= 1
		}
		if rule.dir == 'R' {
			pos += 1
		}
		if pos < lo {
			lo = pos
		}
		if pos > hi {
			hi = pos
		}
		st = rule.next
	}
}

main :: proc() {
	fmt.println("incr machine\n")
	run_utm("qf", "q0", 'B', "111", []Rule{
		{"q0", '1', '1', 'R', "q0"},
		{"q0", 'B', '1', 'S', "qf"},
	})

	fmt.println("\nbusy beaver\n")
	run_utm("halt", "a", '0', "", []Rule{
		{"a", '0', '1', 'R', "b"},
		{"a", '1', '1', 'L', "c"},
		{"b", '0', '1', 'L', "a"},
		{"b", '1', '1', 'R', "b"},
		{"c", '0', '1', 'L', "b"},
		{"c", '1', '1', 'S', "halt"},
	})

	fmt.println("\nsorting test\n")
	run_utm("STOP", "A", '0', "22212212121212", []Rule{
		{"A", '1', '1', 'R', "A"},
		{"A", '2', '3', 'R', "B"},
		{"A", '0', '0', 'L', "E"},
		{"B", '1', '1', 'R', "B"},
		{"B", '2', '2', 'R', "B"},
		{"B", '0', '0', 'L', "C"},
		{"C", '1', '2', 'L', "D"},
		{"C", '2', '2', 'L', "C"},
		{"C", '3', '2', 'L', "E"},
		{"D", '1', '1', 'L', "D"},
		{"D", '2', '2', 'L', "D"},
		{"D", '3', '1', 'R', "A"},
		{"E", '1', '1', 'L', "E"},
		{"E", '0', '0', 'R', "STOP"},
	})
}
