// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os

fn main() {
	file := os.read_file('rsc/unixdict.txt') or { panic(err) }
	mut freq := map[u8]int{}
	for c in file {
		freq[c]++
	}
	for l in u8(`a`) .. u8(`z`) + 1 {
		println('${l.ascii_str()}=${freq[l] + freq[l - 32]}')
	}
}
