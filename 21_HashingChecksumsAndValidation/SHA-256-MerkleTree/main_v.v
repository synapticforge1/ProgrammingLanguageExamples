// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_java.java (Rosetta Code has no V solution); uses V's crypto.sha256. Task text: GFDL 1.3. See ATTRIBUTION.md.
import crypto.sha256
import os

fn sha256_merkle_tree(data []u8, block_size int) []u8 {
	mut digests := [][]u8{}
	mut pos := 0
	for pos < data.len {
		end := if pos + block_size < data.len { pos + block_size } else { data.len }
		digests << sha256.sum256(data[pos..end])
		pos = end
	}
	mut length := digests.len
	if length == 0 {
		return []u8{}
	}
	for length > 1 {
		mut j := 0
		for i := 0; i < length; i += 2 {
			if i + 1 < length {
				mut pair := digests[i].clone()
				pair << digests[i + 1]
				digests[j] = sha256.sum256(pair)
			} else {
				digests[j] = digests[i]
			}
			j++
		}
		length = j
	}
	return digests[0]
}

fn main() {
	filename := if os.args.len > 1 { os.args[1] } else { 'rsc/title.png' }
	data := os.read_bytes(filename) or {
		eprintln('cannot read ${filename}')
		exit(1)
	}
	println(sha256_merkle_tree(data, 1024).hex())
}
