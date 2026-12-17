// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

main :: proc() {
	if len(os.args) == 1 {
		data, err := os.read_entire_file_from_path("notes.txt", context.allocator)
		if err == nil {
			fmt.print(string(data))
		}
	} else {
		old, _ := os.read_entire_file_from_path("notes.txt", context.allocator)
		b: strings.Builder
		strings.write_string(&b, string(old))
		y, mo, d := time.date(time.now())
		h, mi, s := time.clock_from_time(time.now())
		fmt.sbprintf(&b, "%04d-%02d-%02dT%02d:%02d:%02d\n\t", y, int(mo), d, h, mi, s)
		strings.write_string(&b, strings.join(os.args[1:], " "))
		strings.write_string(&b, "\n")
		_ = os.write_entire_file("notes.txt", transmute([]byte)strings.to_string(b))
	}
}
