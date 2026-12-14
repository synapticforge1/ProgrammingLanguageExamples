// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"strings"
)

func encryptTransposition(key int, message string) string {
	padded := []byte(strings.ReplaceAll(message, " ", ""))
	rows := (len(padded) + key - 1) / key
	for len(padded) < rows*key {
		padded = append(padded, 'X')
	}
	ciphertext := make([]byte, 0, len(padded))
	for col := 0; col < key; col++ {
		for row := 0; row < rows; row++ {
			ciphertext = append(ciphertext, padded[col+row*key])
		}
	}
	return string(ciphertext)
}

func decryptTransposition(key int, ciphertext string) string {
	rows := (len(ciphertext) + key - 1) / key
	grid := make([]byte, len(ciphertext))
	idx := 0
	for col := 0; col < key; col++ {
		for row := 0; row < rows; row++ {
			index := col + row*key
			if idx < len(ciphertext) {
				grid[index] = ciphertext[idx]
				idx++
			}
		}
	}
	return string(grid)
}

func main() {
	key := 4
	original := "MEETMEATTHEPARK"
	encrypted := encryptTransposition(key, original)
	decrypted := decryptTransposition(key, encrypted)
	fmt.Printf("Key:       %d\n", key)
	fmt.Printf("Original:  %s\n", original)
	fmt.Printf("Encrypted: %s\n", encrypted)
	fmt.Printf("Decrypted: %s\n", decrypted)
}
