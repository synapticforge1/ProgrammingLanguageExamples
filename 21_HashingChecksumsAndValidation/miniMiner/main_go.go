// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
package main

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"strconv"
	"strings"
)

func mine(text, difficulty string, startNonce, stepBy, limit int) (int, bool) {
	buf := make([]byte, 0, 32)
	for nonce := startNonce; nonce < limit; nonce += stepBy {
		// Create the input string: "Rosetta code" + nonce
		buf = append(buf[:0], text...)
		buf = strconv.AppendInt(buf, int64(nonce), 10)

		// Double SHA-256: the second hash is of the raw bytes of the first
		firstPass := sha256.Sum256(buf)
		finalHash := sha256.Sum256(firstPass[:])

		if strings.HasPrefix(hex.EncodeToString(finalHash[:]), difficulty) {
			return nonce, true
		}
	}
	return 0, false
}

func main() {
	text := "Rosetta code"
	difficulty := "000000"
	rangeLimit := 13000000

	// PASS 1: EVEN
	fmt.Println("Starting PASS 1: Even numbers only...")
	if n, ok := mine(text, difficulty, 0, 2, rangeLimit); ok {
		fmt.Printf("Success! Found in Even Pass. Nonce: %d\n", n)
		return
	}

	// PASS 2: ODD
	fmt.Println("Even Pass failed. Starting PASS 2: Odd numbers only...")
	if n, ok := mine(text, difficulty, 1, 2, rangeLimit); ok {
		fmt.Printf("Success! Found in Odd Pass. Nonce: %d\n", n)
		return
	}

	fmt.Printf("No hash found within the range 0-%d\n", rangeLimit)
}
