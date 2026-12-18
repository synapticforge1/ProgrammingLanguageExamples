// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_odin/ (D82); removal retries (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"
import "core:time"

// Windows can briefly hold a deleted file, so removal retries.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/sqrt.dat")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}

	x := [?]f64{1, 2, 3, 1e11}
	sb: strings.Builder
	for v in x {
		fmt.sbprintf(&sb, "%.3g\t%.5g\n", v, math.sqrt(v))
	}
	if err := os.write_entire_file_from_bytes("work_odin/sqrt.dat", sb.buf[:]); err != nil {
		fmt.println(err)
		return
	}

	// check: read the file back and print it
	data, err := os.read_entire_file_from_path("work_odin/sqrt.dat", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}
	fmt.print(string(data))
	remove_work()
}
