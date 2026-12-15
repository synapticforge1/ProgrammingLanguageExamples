// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"unicode/utf8"
)

func main() {
	for _, u := range []string{"knights", "socks", "brooms"} {
		// "Characters" as runes (unicode code points)
		_, sizeFirst := utf8.DecodeRuneInString(u)
		_, sizeLast := utf8.DecodeLastRuneInString(u)
		fmt.Printf("['%s', '%s', '%s']\n", u[sizeFirst:], u[:len(u)-sizeLast], u[sizeFirst:len(u)-sizeLast])
	}
}
