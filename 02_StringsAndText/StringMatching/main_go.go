// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func tf(b bool) string {
	if b {
		return "True"
	}
	return "False"
}

func match(first, second string) {
	fmt.Printf("%s begins with %s: %s\n", first, second, tf(strings.HasPrefix(first, second)))
	fmt.Printf("%s ends with %s: %s\n", first, second, tf(strings.HasSuffix(first, second)))
	i := strings.Index(first, second)
	if i < 0 {
		fmt.Printf("%s does not contain %s.\n", first, second)
		return
	}
	fmt.Printf("%s contains %s at these indices: %d", first, second, i)
	for start := i + 1; ; {
		if i = strings.Index(first[start:], second); i < 0 {
			break
		}
		fmt.Printf(", %d", start+i)
		start += i + 1
	}
	fmt.Println()
}

func main() {
	match("abracadabra", "abra")
}
