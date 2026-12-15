// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code V (Vlang) solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
module main

pub fn main() {
	u := 'abcdé'
	// V strings are UTF-8 bytes; runes() decodes them to code points
	println(int(u.runes().last()))
}
