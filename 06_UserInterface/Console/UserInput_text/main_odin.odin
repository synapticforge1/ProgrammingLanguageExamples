// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

main :: proc() {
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
	lines: [dynamic]string
	for line in strings.split_lines_iterator(&text) {
		append(&lines, line)
	}

	fmt.print("Enter a Number: ")
	number, ok := strconv.parse_int(strings.trim_space(lines[0] if len(lines) > 0 else ""))
	if !ok {
		fmt.print("Error: Please enter a valid integer for the number.\n")
		return
	}
	fmt.print("Enter a String: ")
	str := lines[1] if len(lines) > 1 else ""
	fmt.printf("\n--- Results ---\nYour input:\n %d %s\n", number, str)
}
