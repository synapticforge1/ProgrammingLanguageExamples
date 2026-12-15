// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code Go solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	var u rune
	for _, u = range "abcdé" { // range decodes UTF-8 into runes; u ends as the last one
	}
	fmt.Println(u)
}
