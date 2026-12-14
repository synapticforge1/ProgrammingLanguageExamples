// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (a space is %20, not +; "-._~" are escaped too). See ATTRIBUTION.md.
import net.urllib

fn main() {
	for s in ['http://foo bar/', "Hello, World! ~-._*'()+ é€"] {
		// query_escape writes a space as "+"; a literal "+" is already %2B, so the swap is safe
		println(urllib.query_escape(s).replace('+', '%20').replace('-', '%2D').replace('.', '%2E').replace('_', '%5F').replace('~', '%7E'))
	}
}
