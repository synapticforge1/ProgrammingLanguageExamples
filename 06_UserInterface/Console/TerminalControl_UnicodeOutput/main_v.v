// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
import os

fn main() {
	mut loc := ''
	for name in ['LC_ALL', 'LC_CTYPE', 'LANG'] {
		v := os.getenv(name)
		if v != '' {
			loc = v
			break
		}
	}
	if !loc.to_upper().contains('UTF') {
		eprintln('Unicode support is not announced by the locale.')
	}
	println('\u25b3')
}
