// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import net.urllib

fn main() {
	for escaped in [
		'http%3A%2F%2Ffoo%20bar%2F',
		'google.com/search?q=%60Abdu%27l-Bah%C3%A1',
		'%25%32%35',
	] {
		u := urllib.query_unescape(escaped)!
		println(u)
	}
}
