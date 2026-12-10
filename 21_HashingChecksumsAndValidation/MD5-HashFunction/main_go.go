// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"crypto/md5"
	"fmt"
)

func main() {
	input := "Hello, World!"
	fmt.Printf("Original Text: %s\n", input)
	fmt.Printf("MD5 Hash:      %s\n", digest(input))
}

var h = md5.New()

func digest(s string) string {
	h.Reset()
	h.Write([]byte(s))
	return fmt.Sprintf("%x", h.Sum(nil))
}
