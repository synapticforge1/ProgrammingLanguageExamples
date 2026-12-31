// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file("rsc/mlijobs.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/mlijobs.txt")
		os.exit(1)
	}
	text := string(data)

	ml, out := 0, 0
	ml_times: [dynamic]string
	for line in strings.split_lines_iterator(&text) {
		f := strings.fields(line)
		defer delete(f)
		if len(f) != 7 {
			fmt.eprintln("unexpected format,", len(f), "fields.")
			os.exit(1)
		}
		if f[1] == "IN" {
			out -= 1
			continue
		}
		out += 1
		if out < ml {
			continue
		}
		if out > ml {
			ml = out
			clear(&ml_times)
		}
		append(&ml_times, f[3])
	}

	fmt.printf("Maximum simultaneous license use is %d at the following times:\n", ml)
	for t in ml_times {
		fmt.printf("  %s\n", t)
	}
}
