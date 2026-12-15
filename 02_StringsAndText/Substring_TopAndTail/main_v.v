// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
	for words in ['knights', 'socks', 'brooms'] {
		println("['${words.substr(1, words.len)}', '${words.substr(0, words.len - 1)}', '${words.runes()[1..words.len - 1].string()}']")
	}
}
