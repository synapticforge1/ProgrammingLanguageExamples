// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main

fn show(s string) {
	println("'" + s.replace('\t', r'\t').replace('\r', r'\r').replace('\n', r'\n') + "'")
}

pub fn main() {
	s := ' \t \r \n String with spaces  \t  \r  \n  '
	ws := ' \t\r\n'
	show(s)
	show(s.trim_left(ws))
	show(s.trim_right(ws))
	show(s.trim(ws))
}
