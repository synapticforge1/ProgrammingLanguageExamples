// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to walk rsc and print sorted bare names. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"path/filepath"
)

func main() {
	// filepath.Glob returns the matches in lexical order
	matches, _ := filepath.Glob("rsc/*.mp3")
	for _, m := range matches {
		fmt.Println(filepath.Base(m))
	}
}
