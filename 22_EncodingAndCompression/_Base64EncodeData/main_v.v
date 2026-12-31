// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (reads the saved rsc/favicon.ico instead of fetching it). See ATTRIBUTION.md.
import encoding.base64
import os

fn main() {
	data := os.read_bytes('rsc/favicon.ico') or {
		println(err)
		exit(-1)
	}
	encoded := base64.encode(data)
	println(encoded)
}
