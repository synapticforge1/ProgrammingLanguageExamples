// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Soundex (Rosetta Code): American Soundex per the NARA rules.
// Keep the first letter; code consonants (BFPV=1, CGJKQSXZ=2, DT=3,
// L=4, MN=5, R=6); collapse adjacent consonants sharing a code, where
// H and W do not break adjacency but vowels (including Y) do; pad or
// truncate to letter + three digits.
fn code_of(ch u8) int {
	return match ch {
		`B`, `F`, `P`, `V` { 1 }
		`C`, `G`, `J`, `K`, `Q`, `S`, `X`, `Z` { 2 }
		`D`, `T` { 3 }
		`L` { 4 }
		`M`, `N` { 5 }
		`R` { 6 }
		else { 0 }
	}
}

fn is_vowel(ch u8) bool {
	return ch in [`A`, `E`, `I`, `O`, `U`, `Y`]
}

fn soundex(word string) string {
	w := word.to_upper()
	first := w[0]
	mut prev := code_of(first)
	mut digits := []u8{}
	for ch in w[1..].bytes() {
		c := code_of(ch)
		if c != 0 {
			if c != prev {
				digits << u8(`0` + c)
			}
			prev = c
		} else if is_vowel(ch) {
			prev = 0
		}
		// H and W leave prev unchanged: they do not separate.
	}
	mut out := first.ascii_str()
	for i in 0 .. 3 {
		out += if i < digits.len { digits[i].ascii_str() } else { '0' }
	}
	return out
}

fn main() {
	names := ['Ashcraft', 'Ashcroft', 'Gauss', 'Ghosh', 'Hilbert', 'Heilbronn', 'Lee', 'Lloyd', 'Moses',
		'Pfister', 'Robert', 'Rupert', 'Rubin', 'Tymczak', 'Soundex', 'Example']
	codes := ['A261', 'A261', 'G200', 'G200', 'H416', 'H416', 'L000', 'L300', 'M220', 'P236', 'R163',
		'R163', 'R150', 'T522', 'S532', 'E251']
	for i, name in names {
		got := soundex(name)
		println(name + ' '.repeat(9 - name.len) + ' -> ${codes[i]} -> ${got == codes[i]}')
	}
}
