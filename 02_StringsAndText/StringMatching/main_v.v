// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module main

fn tf(b bool) string {
	return if b { 'True' } else { 'False' }
}

fn main() {
	s1 := 'abracadabra'
	s2 := 'abra'
	println('${s1} begins with ${s2}: ${tf(s1.starts_with(s2))}')
	println('${s1} ends with ${s2}: ${tf(s1.ends_with(s2))}')
	if s1.contains(s2) {
		mut indices := []string{}
		mut loc := s1.index(s2) or { -1 } // V arrays are 0 based; first char position is 0
		for loc != -1 {
			indices << loc.str()
			loc = s1.index_after(s2, loc + 1) or { -1 }
		}
		println('${s1} contains ${s2} at these indices: ${indices.join(', ')}')
	} else {
		println('${s1} does not contain ${s2}.')
	}
}
