// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
import crypto.sha1

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
fn sha1_xor(data []u8, key string) []u8 {
	mask := sha1.sum(key.bytes())
	mut out := []u8{len: data.len}
	for i, b in data {
		out[i] = b ^ mask[i % mask.len]
	}
	return out
}

fn main() {
	text := 'Default Secret Message'
	key := 'standard-key'
	enc := sha1_xor(text.bytes(), key)
	dec := sha1_xor(enc, key)
	println('Message:   ${text}')
	println('Encrypted: ${enc.hex()}')
	println('Decrypted: ${dec.bytestr()}')
}
