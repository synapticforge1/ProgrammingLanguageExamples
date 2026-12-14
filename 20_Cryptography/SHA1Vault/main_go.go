// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
package main

import (
	"crypto/sha1"
	"encoding/hex"
	"fmt"
)

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
func sha1Xor(data []byte, key string) []byte {
	mask := sha1.Sum([]byte(key))
	out := make([]byte, len(data))
	for i, b := range data {
		out[i] = b ^ mask[i%len(mask)]
	}
	return out
}

func main() {
	text := "Default Secret Message"
	key := "standard-key"
	enc := sha1Xor([]byte(text), key)
	dec := sha1Xor(enc, key)
	fmt.Printf("Message:   %s\n", text)
	fmt.Printf("Encrypted: %s\n", hex.EncodeToString(enc))
	fmt.Printf("Decrypted: %s\n", string(dec))
}
