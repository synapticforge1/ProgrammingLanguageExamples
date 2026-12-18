// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file_from_path("rsc/input.txt", context.allocator)
	if err != nil {
		fmt.println("File 'input.txt' not found.")
		return
	}
	text := string(data)

	// lines as Python's readlines() counts them: empty lines count, a final newline adds none
	lines := strings.split(text, "\n")
	count := len(lines)
	if count > 0 && len(lines[count - 1]) == 0 {
		count -= 1
	}
	if count < 7 {
		fmt.printf("There are only %d lines in the file\n", count)
		return
	}
	line7 := strings.trim_space(lines[6])
	if len(line7) == 0 {
		fmt.println("The seventh line is empty")
	} else {
		fmt.printf("The seventh line is : %s\n", line7)
	}
}
