// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_v/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
import os
import time

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work string) {
	for _ in 0 .. 50 {
		os.rmdir_all(work) or {}
		if !os.exists(work) {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	panic('cannot remove ' + work)
}

fn main() {
	work := 'work_v'
	remove_work(work)
	os.mkdir_all(work) or { panic(err) }

	dir_paths := ['docs']
	file_paths := ['output.txt']

	for path in dir_paths {
		os.mkdir(work + '/' + path) or {
			println('${path} already exists')
			continue
		}
		println('${path} successfully created')
	}
	for path in file_paths {
		mut f := os.create(work + '/' + path) or {
			println('${path} already exists')
			continue
		}
		f.close()
		println('${path} successfully created')
	}

	println('Filesystem root skipped (D82): creating files there needs administrator rights')
	remove_work(work)
}
