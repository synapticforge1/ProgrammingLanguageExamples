// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
import term

fn main() {
	mut columns := 80 // fallback when stdout is not a console (D65)
	mut rows := 25
	if os.is_atty(1) > 0 {
		columns, rows = term.get_terminal_size()
	}
	println('(${columns}, ${rows})')
}
