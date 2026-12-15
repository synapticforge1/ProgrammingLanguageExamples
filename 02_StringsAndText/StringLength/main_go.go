// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"unicode/utf8"
)

func main() {
	for _, s := range []string{"Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"} {
		fmt.Printf("%s: %d bytes, %d characters\n", s, len(s), utf8.RuneCountInString(s))
	}
}
