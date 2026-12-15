// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn tokenize_string(s string, sep u8, escape u8) ![]string {
	mut tokens := []string{}
	mut runes := []u8{}
	mut in_escape := false
	for r in s {
		if in_escape {
			in_escape = false
			runes << r
		} else if r == escape {
			in_escape = true
		} else if r == sep {
			tokens << runes.bytestr()
			runes = runes[..0].clone()
		} else {
			runes << r
		}
	}
	tokens << runes.bytestr()
	if in_escape {
		return error("invalid terminal escape")
	}
	return tokens
}

const sample = "one^|uno||three^^^^|four^^^|^cuatro|"
const separator = `|`
const escape = `^`
fn main() {
	tokens := tokenize_string(sample, separator, escape)!
	println(tokens)
}
