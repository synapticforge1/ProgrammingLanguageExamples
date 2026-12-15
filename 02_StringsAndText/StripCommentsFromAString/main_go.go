// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (the markers are a parameter). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
	"unicode"
)

func stripComment(source, commentChars string) string {
	if cut := strings.IndexAny(source, commentChars); cut >= 0 {
		return strings.TrimRightFunc(source[:cut], unicode.IsSpace)
	}
	return source
}

func main() {
	const s = "apples ; pears # and bananas"
	fmt.Println(stripComment(s, ";#"))
	fmt.Println(stripComment(s, "!"))
}
