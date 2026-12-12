// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_c.c.
package main

import "core:fmt"
import "core:strconv"
import "core:time"

main :: proc() {
	start := time.now()

	// Pre-allocated buffer; 1,000,000 numbers need 6,888,896 bytes.
	output := make([]u8, 8000000)
	length := 0
	tmp: [32]u8
	for i in 1 ..= 1000000 {
		s := strconv.write_int(tmp[:], i64(i), 10)
		for ch in transmute([]u8)s {
			output[length] = ch
			length += 1
		}
		output[length] = ' '
		length += 1
	}

	ms := time.duration_milliseconds(time.since(start))
	fmt.eprintfln("%f milli-s", ms)

	// The string itself is not printed (about 6.9 MB); a summary read back from it is.
	count := 0
	for i in 0 ..< length {
		if output[i] == ' ' {
			count += 1
		}
	}
	end := length - 1 // the trailing space
	first := end
	for first > 0 && output[first - 1] != ' ' {
		first -= 1
	}
	fmt.printfln("Built a string of %d numbers: %d characters", count, length)
	fmt.printfln("Last number: %s", string(output[first:end]))
	delete(output)
}
