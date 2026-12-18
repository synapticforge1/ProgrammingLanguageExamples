// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_v/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import os
import time

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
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
	os.mkdir_all('work_v/docs') or { panic(err) }
	os.cp('docs/input.txt', 'work_v/docs/input.txt') or { panic(err) }
	// rename a file in its directory
	os.mv('work_v/docs/input.txt', 'work_v/docs/output.txt') or { panic(err) }
	println('Renamed docs/input.txt to docs/output.txt')
	// rename a directory
	for attempt := 0; ; attempt++ {
		os.mv('work_v/docs', 'work_v/mydocs') or {
			if attempt >= 100 {
				panic(err)
			}
			time.sleep(20 * time.millisecond)
			continue
		}
		break
	}
	println('Renamed docs to mydocs')
	println('mydocs/output.txt exists: ${os.exists('work_v/mydocs/output.txt')}')
	remove_work()
	println('Filesystem root: skipped (needs administrator rights)')
}
