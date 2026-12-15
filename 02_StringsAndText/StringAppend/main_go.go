// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func main() {
	var s strings.Builder
	s.WriteString("12345678")
	s.WriteString("9!")
	fmt.Println(s.String())
}
