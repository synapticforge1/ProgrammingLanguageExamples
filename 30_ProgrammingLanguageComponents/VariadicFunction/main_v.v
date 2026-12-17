// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_py.py (Rosetta Code has no V solution; its "V" section is a different language). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn print_all(things ...string) {
	for x in things {
		println(x)
	}
}

fn main() {
	print_all('Mary', 'had', 'a', 'little', 'lamb')
	args := ['Rosetta', 'Code', 'Is', 'Awesome!']
	print_all(...args)
}
