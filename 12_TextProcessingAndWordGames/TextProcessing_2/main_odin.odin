// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

FILENAME :: "rsc/readings.txt"
READINGS :: 24 // per line
FIELDS :: READINGS * 2 + 1 // per line

main :: proc() {
	data, err := os.read_entire_file(FILENAME, context.allocator)
	if err != nil {
		fmt.eprintln("cannot read", FILENAME)
		os.exit(1)
	}
	text := string(data)

	count, invalid, all_good := 0, 0, 0
	// dates in first-seen order, with how often each occurs
	m := make(map[string]int)
	order: [dynamic]string
	for line in strings.split_lines_iterator(&text) {
		count += 1
		f := strings.fields(line)
		defer delete(f)
		if len(f) != FIELDS {
			invalid += 1
			continue
		}
		if m[f[0]] == 0 {
			append(&order, f[0])
		}
		m[f[0]] += 1
		good := 0
		for i := 1; i < FIELDS; i += 2 {
			flag, _ := strconv.parse_int(f[i + 1])
			if flag >= 1 { // value is good
				good += 1
			}
		}
		if good == READINGS {
			all_good += 1
		}
	}

	fmt.println("File = " + FILENAME)
	fmt.println("\nDuplicated dates:")
	for d in order {
		if m[d] > 1 {
			fmt.printf("  %s (%d times)\n", d, m[d])
		}
	}
	fmt.printf("\nTotal number of records   : %d\n", count)
	fmt.printf("Number of invalid records : %d (%.2f%%)\n", invalid, f64(invalid) / f64(count) * 100)
	fmt.printf("Number which are all good : %d (%.2f%%)\n", all_good, f64(all_good) / f64(count) * 100)
}
