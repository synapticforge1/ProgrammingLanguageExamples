// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn swapcase(s string) string {
	mut out := []u8{}
	for c in s.bytes() {
		if c >= u8(`A`) && c <= u8(`Z`) {
			out << c + 32
		} else if c >= u8(`a`) && c <= u8(`z`) {
			out << c - 32
		} else {
			out << c
		}
	}
	return out.bytestr()
}

fn capitalize(s string) string {
	if s.len == 0 {
		return s
	}
	return s[..1].to_upper() + s[1..].to_lower()
}

// like Python's str.title(): a letter after a non-letter starts a word
fn title(s string) string {
	mut out := ''
	mut prev_alpha := false
	for c in s.bytes() {
		a := (c >= u8(`a`) && c <= u8(`z`)) || (c >= u8(`A`) && c <= u8(`Z`))
		ch := c.ascii_str()
		if a {
			out += if prev_alpha { ch.to_lower() } else { ch.to_upper() }
		} else {
			out += ch
		}
		prev_alpha = a
	}
	return out
}

// like Python's string.capwords(): capitalize each space-separated word
fn capwords(s string) string {
	words := s.split(' ').map(capitalize(it))
	return words.join(' ')
}

fn main() {
	s := 'alphaBETA'
	println(s.to_upper())
	println(s.to_lower())
	println(swapcase(s))
	println(capitalize('fOo bAR'))
	println(title('fOo bAR'))
	println(capwords('fOo bAR'))
	println(title("foo's bar"))
	println(capwords("foo's bar"))
}
