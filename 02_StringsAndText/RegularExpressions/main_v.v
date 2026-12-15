// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import regex

fn main() {
	mut r1 := regex.regex_opt('^.*string$')!
	mut r2 := regex.regex_opt(' a ')!
	s1 := 'This is a string'
	s2 := r2.replace(s1, ' another ')
	if r1.matches_string(s1) {
		println('Ends with string.')
	}
	println(s2)
}
