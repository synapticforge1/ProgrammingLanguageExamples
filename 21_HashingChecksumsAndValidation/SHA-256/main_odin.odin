// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Transliterated from main_go.go (Rosetta Code has no Odin solution); SHA-256 comes from core:crypto/hash. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:crypto/hash"
import "core:fmt"

main :: proc() {
	digest: [32]u8
	hash.hash_string_to_buffer(.SHA256, "Rosetta code", digest[:])
	for b in digest {
		fmt.printf("%02x", b)
	}
	fmt.println()
}
