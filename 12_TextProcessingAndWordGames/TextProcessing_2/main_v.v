// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

fn main() {
	mut count := 0
	mut invalid := 0
	mut all_good := 0
	mut date_map := map[string]int{}
	mut order := []string{} // dates in first-seen order
	for line in os.read_lines('rsc/readings.txt')! {
		count++
		fields := line.fields()
		if fields.len == 49 {
			date := fields[0]
			if date !in date_map {
				order << date
			}
			date_map[date]++
			mut good := 0
			for i := 2; i < fields.len; i += 2 {
				if fields[i].int() >= 1 {
					good++
				}
			}
			if good == 24 {
				all_good++
			}
		} else {
			invalid++
		}
	}
	println('File = rsc/readings.txt')
	println('\nDuplicated dates:')
	for d in order {
		if date_map[d] > 1 {
			println('  ${d} (${date_map[d]} times)')
		}
	}
	println('\nTotal number of records   : ${count}')
	println('Number of invalid records : ${invalid} (${f64(invalid) / f64(count) * 100.0:.2f}%)')
	println('Number which are all good : ${all_good} (${f64(all_good) / f64(count) * 100.0:.2f}%)')
}
