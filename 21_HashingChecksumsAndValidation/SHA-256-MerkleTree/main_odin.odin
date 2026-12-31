// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_go.go (Rosetta Code has no Odin solution); SHA-256 comes from core:crypto/hash. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:crypto/hash"
import "core:fmt"
import "core:os"

BLOCK_SIZE :: 1024
DIGEST_LENGTH :: 32

main :: proc() {
	filename := len(os.args) > 1 ? os.args[1] : "rsc/title.png"
	data, err := os.read_entire_file_from_path(filename, context.allocator)
	if err != nil {
		fmt.eprintln("cannot read", filename)
		os.exit(1)
	}
	defer delete(data)

	hashes: [dynamic][DIGEST_LENGTH]u8
	defer delete(hashes)
	for pos := 0; pos < len(data); pos += BLOCK_SIZE {
		end := min(pos + BLOCK_SIZE, len(data))
		digest: [DIGEST_LENGTH]u8
		hash.hash_bytes_to_buffer(.SHA256, data[pos:end], digest[:])
		append(&hashes, digest)
	}
	length := len(hashes)
	if length == 0 {
		return
	}
	for length > 1 {
		j := 0
		for i := 0; i < length; i, j = i + 2, j + 1 {
			if i + 1 < length {
				pair: [2 * DIGEST_LENGTH]u8
				copy(pair[:DIGEST_LENGTH], hashes[i][:])
				copy(pair[DIGEST_LENGTH:], hashes[i + 1][:])
				hash.hash_bytes_to_buffer(.SHA256, pair[:], hashes[j][:])
			} else {
				hashes[j] = hashes[i]
			}
		}
		length = j
	}
	for b in hashes[0] {
		fmt.printf("%02x", b)
	}
	fmt.println()
}
