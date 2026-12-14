// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_go.go.
package main

import "core:fmt"

encrypt_transposition :: proc(key: int, message: string) -> string {
	padded: [dynamic]u8
	for i in 0 ..< len(message) {
		if message[i] != ' ' {
			append(&padded, message[i])
		}
	}
	rows := (len(padded) + key - 1) / key
	for len(padded) < rows * key {
		append(&padded, 'X')
	}
	out := make([]u8, len(padded))
	k := 0
	for col in 0 ..< key {
		for row in 0 ..< rows {
			out[k] = padded[col + row * key]
			k += 1
		}
	}
	return string(out)
}

decrypt_transposition :: proc(key: int, ciphertext: string) -> string {
	rows := (len(ciphertext) + key - 1) / key
	grid := make([]u8, len(ciphertext))
	idx := 0
	for col in 0 ..< key {
		for row in 0 ..< rows {
			index := col + row * key
			if idx < len(ciphertext) {
				grid[index] = ciphertext[idx]
				idx += 1
			}
		}
	}
	return string(grid)
}

main :: proc() {
	key := 4
	original := "MEETMEATTHEPARK"
	encrypted := encrypt_transposition(key, original)
	decrypted := decrypt_transposition(key, encrypted)
	fmt.printfln("Key:       %d", key)
	fmt.printfln("Original:  %s", original)
	fmt.printfln("Encrypted: %s", encrypted)
	fmt.printfln("Decrypted: %s", decrypted)
}
