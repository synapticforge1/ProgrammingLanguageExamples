// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"crypto/sha1"
	"fmt"
)

func main() {
	h := sha1.New()
	h.Write([]byte("Ars longa, vita brevis"))
	fmt.Printf("%x\n", h.Sum(nil))
}
