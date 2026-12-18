// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to work in work_v/ on a copy of rsc/data.csv instead of creating input.csv (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
// Reads a CSV file, appends a 'SUM' column with the row sums (the
// change suggested by the task), and writes the result back to a
// file. It uses V's standard encoding.csv reader/writer, which
// handle generic CSV. Standard library only.
module main

import encoding.csv
import os
import time

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work() {
	for _ in 0 .. 50 {
		os.rmdir_all('work_v') or {}
		if !os.exists('work_v') {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	panic('cannot remove work_v')
}

fn main() {
	remove_work()
	os.mkdir_all('work_v') or { panic(err) }
	os.cp('rsc/data.csv', 'work_v/input.csv') or { panic(err) }

	raw := os.read_file('work_v/input.csv') or { panic(err) }
	mut reader := csv.new_reader(raw)
	mut rows := [][]string{}
	for {
		row := reader.read() or { break }
		rows << row
	}

	mut out := [][]string{}
	out << rows[0].clone()
	out[0] << 'SUM'
	for i in 1 .. rows.len {
		mut row := rows[i].clone()
		mut sum := 0
		for cell in rows[i] {
			sum += cell.int()
		}
		row << '${sum}'
		out << row
	}

	mut writer := csv.new_writer()
	for row in out {
		writer.write(row) or { panic(err) }
	}
	result := writer.str()
	os.write_file('work_v/output.csv', result) or { panic(err) }
	print(result)
	remove_work()
}
