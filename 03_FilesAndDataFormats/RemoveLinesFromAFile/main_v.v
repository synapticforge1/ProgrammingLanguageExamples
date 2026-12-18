// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// remove_lines is the RC code; main copies rsc/input_original.txt into a fresh work_v/ folder (D82) in place of the RC demo file, prints, removes 3 lines from line 2, prints again and cleans up (retries removal: Windows can briefly hold a deleted file); print_file is new.
import os
import time

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
fn remove_work() {
	for _ in 0 .. 50 {
		os.rmdir_all("work_v") or {}
		if !os.exists("work_v") {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	panic("cannot remove work_v")
}

fn remove_lines(path string, start int, count int) ! {
	lines := os.read_lines(path)!
	if start < 1 || start + count - 1 > lines.len {
		return error('cannot remove lines ${start}..${start + count - 1}: file has only ${lines.len} lines')
	}
	mut kept := []string{}
	for i, line in lines {
		if i + 1 < start || i + 1 >= start + count {
			kept << line
		}
	}
	os.write_file(path, kept.join('\n') + '\n')!
}

fn print_file(path string, message string) {
	println('\nContents of ${os.file_name(path)} ${message}:')
	for line in os.read_lines(path) or { [] } {
		println(line.trim_space())
	}
}

fn main() {
	remove_work()
	os.mkdir_all('work_v') or { panic(err) }
	path := 'work_v/input.txt'
	os.cp('rsc/input_original.txt', path) or { panic(err) }
	print_file(path, 'before removal')
	remove_lines(path, 2, 3) or { panic(err) }
	print_file(path, 'after removal of 3 lines starting from the second')
	remove_work()
}
