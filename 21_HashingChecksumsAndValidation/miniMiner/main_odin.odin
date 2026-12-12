// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_go.go. The SHA-256 is core:crypto/hash.
package main

import "core:crypto/hash"
import "core:fmt"
import "core:strconv"

// Returns the first nonce >= start_nonce (stepping by step_by, below limit) whose double SHA-256 hex digest
// starts with difficulty, or -1.
mine :: proc(text, difficulty: string, start_nonce, step_by, limit: int) -> int {
	input: [64]byte
	num: [32]byte
	first_pass: [32]byte
	final_hash: [32]byte
	for nonce := start_nonce; nonce < limit; nonce += step_by {
		// Create the input string: "Rosetta code" + nonce
		n := copy(input[:], text)
		digits := strconv.write_int(num[:], i64(nonce), 10)
		n += copy(input[n:], digits)

		// Double SHA-256: the second hash is of the raw bytes of the first
		hash.hash_bytes_to_buffer(.SHA256, input[:n], first_pass[:])
		hash.hash_bytes_to_buffer(.SHA256, first_pass[:], final_hash[:])

		// Compare the start of the hex digest with the difficulty string
		ok := true
		for i in 0 ..< len(difficulty) {
			nib: u8 = final_hash[i / 2] >> 4 if i % 2 == 0 else final_hash[i / 2] & 15
			hc: u8 = '0' + nib if nib < 10 else 'a' + nib - 10
			if hc != difficulty[i] {
				ok = false
				break
			}
		}
		if ok {
			return nonce
		}
	}
	return -1
}

main :: proc() {
	text := "Rosetta code"
	difficulty := "000000"
	range_limit := 13000000

	// PASS 1: EVEN
	fmt.println("Starting PASS 1: Even numbers only...")
	result := mine(text, difficulty, 0, 2, range_limit)
	if result >= 0 {
		fmt.printfln("Success! Found in Even Pass. Nonce: %d", result)
		return
	}

	// PASS 2: ODD
	fmt.println("Even Pass failed. Starting PASS 2: Odd numbers only...")
	result = mine(text, difficulty, 1, 2, range_limit)
	if result >= 0 {
		fmt.printfln("Success! Found in Odd Pass. Nonce: %d", result)
		return
	}

	fmt.printfln("No hash found within the range 0-%d", range_limit)
}
