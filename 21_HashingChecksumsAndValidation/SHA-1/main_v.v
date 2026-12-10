// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import crypto.sha1

fn main() {
	mut h := sha1.new()
	h.write('Ars longa, vita brevis'.bytes()) or { panic(err) }
	println(h.sum([]).map(it.hex()).join(''))
}
