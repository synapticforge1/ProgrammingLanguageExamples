// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no V (Vlang) solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Interactive session (D54):
//    $ v repl
//    >>> fn f(a string, b string, sep string) string { return a + sep + sep + b }
//    >>> f("Rosetta", "Code", ":")
//    'Rosetta::Code'
// This program runs the same definition and call as a file.

module main

fn f(a string, b string, sep string) string {
	return a + sep + sep + b
}

fn main() {
	println(f('Rosetta', 'Code', ':'))
}
