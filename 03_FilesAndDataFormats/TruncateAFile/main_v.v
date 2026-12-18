// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// os.truncate opens the file with O_TRUNC and so loses the kept bytes (the RC page's own output shows zeros), so the
// prefix is read first and written back, one of the methods the task allows.
import os
import time

// retries removal (Windows can briefly hold a deleted file)
fn remove_work() {
	for _ in 0 .. 50 {
		os.rmdir_all('work_v') or {}
		if !os.exists('work_v') {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	os.rmdir_all('work_v') or { panic(err) }
}

fn truncate_file(path string, new_size u64) {
	if !os.is_file(path) {
		println('File not found')
		return
	}
	if new_size >= os.file_size(path) {
		println("Requested file size isn't less than existing size")
		return
	}
	keep := os.read_bytes(path) or { panic(err) }
	os.write_file(path, keep[..int(new_size)].bytestr()) or { panic(err) }
	println('Truncated test.txt to ${new_size} bytes')
}

fn main() {
	remove_work()
	os.mkdir_all('work_v') or { panic(err) }
	path := 'work_v/test.txt'
	os.cp('rsc/test.txt', path) or { panic(err) }
	println('before: test.txt has ${os.file_size(path)} bytes')
	truncate_file(path, 10)
	text := os.read_file(path) or { panic(err) }
	println('after: test.txt has ${os.file_size(path)} bytes: ${text}')
	truncate_file(path, 10)
	truncate_file('work_v/missing.txt', 5)
	remove_work()
}
