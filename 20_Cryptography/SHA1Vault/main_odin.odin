// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
package main

import "core:crypto/legacy/sha1"
import "core:fmt"

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
sha1_xor :: proc(data: []byte, key: string) -> []byte {
	mask: [sha1.DIGEST_SIZE]byte
	ctx: sha1.Context
	sha1.init(&ctx)
	sha1.update(&ctx, transmute([]byte)key)
	sha1.final(&ctx, mask[:])
	out := make([]byte, len(data))
	for b, i in data {
		out[i] = b ~ mask[i % len(mask)]
	}
	return out
}

main :: proc() {
	text := "Default Secret Message"
	key := "standard-key"
	enc := sha1_xor(transmute([]byte)text, key)
	dec := sha1_xor(enc, key)
	fmt.printfln("Message:   %s", text)
	fmt.print("Encrypted: ")
	for b in enc {
		fmt.printf("%02x", b)
	}
	fmt.println()
	fmt.printfln("Decrypted: %s", string(dec))
}
