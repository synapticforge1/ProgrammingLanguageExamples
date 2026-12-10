// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"crypto/sha256"
	"fmt"
	"log"
)

func main() {
	h := sha256.New()
	if _, err := h.Write([]byte("Rosetta code")); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("%x\n", h.Sum(nil))
}
