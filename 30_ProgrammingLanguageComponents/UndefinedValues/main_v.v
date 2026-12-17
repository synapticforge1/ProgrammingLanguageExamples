// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V forbids reading an uninitialised option and has no null for ordinary types; an option (?T) holds none.
type Value = string | int

fn check(name ?Value, which string) {
	if name == none {
		println('name is undefined at ${which} check')
	}
}

fn main() {
	mut name := ?Value(none)
	check(name, 'first')
	name = Value('Chocolate')
	check(name, 'second')
	name = none
	check(name, 'third')
	name = Value(42)
	check(name, 'fourth')
	println('Done')
}
