// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

query :: proc(data: []u8, length: ^int) -> bool {
	message := "Here am I"
	if length^ < len(message) {
		return false
	}
	copy(data, message)
	length^ = len(message)
	return true
}

main :: proc() {
	line_buf: [64]u8
	n, _ := os.read(os.stdin, line_buf[:])
	line := string(line_buf[:n])
	if len(line) == 0 {
		return
	}
	size, ok := strconv.parse_int(strings.trim_space(line))
	if !ok {
		return
	}
	data := make([]u8, max(size, 16))
	if query(data, &size) {
		fmt.println(string(data[:size]))
	}
}
