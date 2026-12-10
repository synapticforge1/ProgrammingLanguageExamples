// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import crypto.md5

fn main() {
	input := 'Hello, World!'
	println('Original Text: ${input}')
	println('MD5 Hash:      ${md5.hexhash(input)}')
}
