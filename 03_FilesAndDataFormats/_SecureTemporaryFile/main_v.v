// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V has no mkstemp, and os.open_file cannot ask for O_EXCL, so the file is opened through C open with O_CREAT | O_EXCL; a name collision picks a new random name.
import os
import rand

#include <fcntl.h>

$if windows {
	#include <io.h>

	fn C._open(&char, int, int) int
} $else {
	fn C.open(&char, int, int) int
}

fn C.write(int, voidptr, int) int
fn C.close(int) int

fn open_exclusive(path string) int {
	$if windows {
		// _O_RDWR | _O_CREAT | _O_EXCL | _O_BINARY, read/write for the owner
		return C._open(&char(path.str), 0x0002 | 0x0100 | 0x0400 | 0x8000, 0x0100 | 0x0080)
	} $else {
		return C.open(&char(path.str), C.O_RDWR | C.O_CREAT | C.O_EXCL, 0o600)
	}
}

fn main() {
	mut path := ''
	mut fd := -1
	for _ in 0 .. 100 {
		path = os.join_path(os.temp_dir(), 'example_${rand.hex(8)}.tmp')
		fd = open_exclusive(path)
		if fd >= 0 {
			break
		}
	}
	if fd < 0 {
		panic('cannot create a temporary file')
	}
	println('Temporary file created exclusively - Exists: ${os.exists(path)}')
	text := 'Hello, temporary file'
	C.write(fd, text.str, text.len)
	C.close(fd)
	back := os.read_file(path) or { panic(err) }
	println('Wrote and read back: ${back}')
	os.rm(path) or { panic(err) }
	println('Cleanup Check - Exists: ${os.exists(path)}')
}
