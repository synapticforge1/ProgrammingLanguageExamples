// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"regexp"
)

func main() {
	str := "This is a string"

	// Test
	matched, _ := regexp.MatchString("string$", str)
	if matched {
		fmt.Println("Ends with string.")
	}

	// Substitute
	pattern := regexp.MustCompile(" a ")
	result := pattern.ReplaceAllString(str, " another ")
	fmt.Println(result)
}
