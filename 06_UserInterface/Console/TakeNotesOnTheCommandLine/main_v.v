// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
import time

fn main() {
	if os.args.len == 1 {
		if os.exists('notes.txt') {
			print(os.read_file('notes.txt') or { '' })
		}
	} else {
		mut f := os.open_append('notes.txt') or { return }
		f.write_string(time.now().format_ss().replace(' ', 'T') + '\n') or {}
		f.write_string('\t' + os.args[1..].join(' ') + '\n') or {}
		f.close()
	}
}
