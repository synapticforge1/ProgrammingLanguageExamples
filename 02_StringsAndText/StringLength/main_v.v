// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module main

pub fn main() {
	for s in ['Hello, World!', 'møøse', '𝔘𝔫𝔦𝔠𝔬𝔡𝔢'] {
		println('${s}: ${s.len} bytes, ${s.runes().len} characters')
	}
}
