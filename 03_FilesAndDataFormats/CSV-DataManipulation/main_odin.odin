// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_odin/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:time"

// Windows can briefly hold a deleted file, so removal retries.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/data.csv")
		os.remove("work_odin/data_revised.csv")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
	os.remove("work_odin")
	if os.exists("work_odin") {
		fmt.eprintln("cannot remove work_odin")
		os.exit(1)
	}
}

// sum of a row of integers, or "NA" when a cell is not a number
sum_row :: proc(row: []string) -> string {
	total := 0
	for cell in row {
		x, ok := strconv.parse_int(strings.trim_space(cell))
		if !ok {
			return "NA"
		}
		total += x
	}
	return fmt.aprintf("%d", total)
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}
	sample, rerr := os.read_entire_file_from_path("rsc/data.csv", context.allocator)
	if rerr != nil {
		fmt.println(rerr)
		return
	}
	if werr := os.write_entire_file_from_bytes("work_odin/data.csv", sample); werr != nil {
		fmt.println(werr)
		return
	}

	data, derr := os.read_entire_file_from_path("work_odin/data.csv", context.allocator)
	if derr != nil {
		fmt.println(derr)
		return
	}
	text := strings.trim_space(string(data))
	out: strings.Builder
	first := true
	for line in strings.split_lines_iterator(&text) {
		row := strings.split(line, ",")
		extra := "SUM" if first else sum_row(row)
		first = false
		fmt.sbprintf(&out, "%s,%s\n", strings.trim_right_space(line), extra)
	}
	if werr := os.write_entire_file_from_bytes("work_odin/data_revised.csv", out.buf[:]); werr != nil {
		fmt.println(werr)
		return
	}

	result, oerr := os.read_entire_file_from_path("work_odin/data_revised.csv", context.allocator)
	if oerr != nil {
		fmt.println(oerr)
		return
	}
	fmt.print(string(result))
	remove_work()
}
