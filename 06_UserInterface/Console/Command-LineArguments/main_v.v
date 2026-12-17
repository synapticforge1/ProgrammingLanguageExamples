// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Transliterated from main_py.py (the Rosetta Code V entry is not a V program: it shows a shell session). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

fn main() {
	for i, arg in os.args[1..] {
		println('argument #${i} is ${arg}')
	}
}
