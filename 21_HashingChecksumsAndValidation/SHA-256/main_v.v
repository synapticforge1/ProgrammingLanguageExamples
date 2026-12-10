// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import crypto.sha256

fn main() {

	mut h := sha256.new()
	h.write('Rosetta code'.bytes())!
	println('${h.sum([]u8{}).hex()}')
}
