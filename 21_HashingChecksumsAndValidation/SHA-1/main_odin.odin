// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Transliterated from main_go.go (Rosetta Code has no Odin solution), using Odin's core:crypto/hash. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:crypto/hash"
import "core:fmt"

main :: proc() {
	input := "Ars longa, vita brevis"
	digest: [20]byte
	size := hash.DIGEST_SIZES[hash.Algorithm.Insecure_SHA1]
	hash.hash_bytes_to_buffer(.Insecure_SHA1, transmute([]byte)input, digest[:])
	for i in 0 ..< size {
		fmt.printf("%02x", digest[i])
	}
	fmt.println()
}
