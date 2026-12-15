// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
)

func main() {
	str := "Mary had a %s lamb."
	txt := "little"
	out := fmt.Sprintf(str, txt)
	fmt.Println(out)
}
