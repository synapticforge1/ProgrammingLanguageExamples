// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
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
		fmt.printfln("Can't open %s", FILENAME)
		os.exit(1)
	}

	bad_run, max_run: int
	bad_date, max_date: string
	file_sum: f64
	file_accept: int

	end_bad_run :: proc(bad_run, max_run: ^int, max_date: ^string, date: string) {
		if bad_run^ > max_run^ {
			max_run^ = bad_run^
			max_date^ = date
		}
		bad_run^ = 0
	}

	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		f := strings.fields(line)
		defer delete(f)
		if len(f) == 0 {
			continue
		}
		bad_date = f[0]
		if len(f) != FIELDS {
			fmt.printfln("Line:  %s does not have 49 fields and has been ignored", f[0])
			continue
		}
		accept: int
		sum: f64
		for i := 1; i < FIELDS; i += 2 {
			flag, _ := strconv.parse_int(f[i + 1])
			if flag <= 0 { // value is bad
				bad_run += 1
			} else { // value is good
				end_bad_run(&bad_run, &max_run, &max_date, f[0])
				value, _ := strconv.parse_f64(f[i])
				sum += value
				accept += 1
			}
		}
		avg := 0.0
		if accept > 0 {
			avg = sum / f64(accept)
		}
		fmt.printfln("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f", f[0], READINGS - accept, accept, sum, avg)
		file_sum += sum
		file_accept += accept
	}
	end_bad_run(&bad_run, &max_run, &max_date, bad_date)

	average := 0.0
	if file_accept > 0 {
		average = file_sum / f64(file_accept)
	}
	fmt.println("\nFile     = readings.txt")
	fmt.printfln("Total    = %7.3f", file_sum)
	fmt.println("Readings =", file_accept)
	fmt.printfln("Average  = %-7.3f", average)
	fmt.printfln("\nMaximum run of %d consecutive false readings", max_run)
	fmt.printfln("ends at line starting with date: %s", max_date)
}
