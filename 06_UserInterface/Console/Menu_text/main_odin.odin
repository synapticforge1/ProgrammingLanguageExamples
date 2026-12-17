// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

items := [5]string{"fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit"}

// All of stdin, split into lines when first needed.
lines: [dynamic]string
next_line := 0

read_stdin :: proc() {
	all: [dynamic]u8
	buf: [4096]u8
	for {
		n, _ := os.read(os.stdin, buf[:])
		if n <= 0 {
			break
		}
		append(&all, ..buf[:n])
	}
	text := string(all[:])
	for line in strings.split_lines_iterator(&text) {
		append(&lines, line)
	}
}

// Returns the chosen item, or "Exit" when stdin ends.
menu :: proc() -> string {
	for {
		fmt.print("\n   M E N U\n\n")
		for item, i in items {
			fmt.printf("%d: %s\n", i + 1, item)
		}
		fmt.printf("\nEnter your choice 1 - %d : ", len(items))
		if next_line >= len(lines) {
			return "Exit"
		}
		line := lines[next_line]
		next_line += 1
		index, ok := strconv.parse_int(strings.trim_space(line))
		if ok && index >= 1 && index <= len(items) {
			return items[index - 1]
		}
	}
}

main :: proc() {
	read_stdin()
	for {
		choice := menu()
		if choice == "Exit" {
			fmt.print("\nGoodbye!\n")
			break
		}
		fmt.printf("\nYou chose : %s\n", choice)
	}
}
