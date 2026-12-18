// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_v/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import os
import time

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
fn remove_work() {
	for _ in 0 .. 50 {
		os.rmdir_all('work_v') or {}
		if !os.exists('work_v') {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	println('Error: cannot remove work_v')
	exit(1)
}

fn main() {
	remove_work()
	os.mkdir_all('work_v') or { println('Error: failed to create folder.') exit(1) }

	os.write_file('work_v/filename.txt', 'Old content, longer than the new text.') or {println('Error: failed to write.') exit(1)}
	println('wrote filename.txt (${os.file_size('work_v/filename.txt')} bytes)')

	os.write_file('work_v/filename.txt', 'Sample text.') or {println('Error: failed to write.') exit(1)}
	println('overwrote filename.txt (${os.file_size('work_v/filename.txt')} bytes)')

	back := os.read_file('work_v/filename.txt') or { '' }
	println('read back: ${back}')
	remove_work()
}
