// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
package main

import (
	"fmt"
	"os"
	"strings"
)

func main() {
	loc := ""
	for _, name := range []string{"LC_ALL", "LC_CTYPE", "LANG"} {
		if v := os.Getenv(name); v != "" {
			loc = v
			break
		}
	}
	if !strings.Contains(strings.ToUpper(loc), "UTF") {
		fmt.Fprintln(os.Stderr, "Unicode support is not announced by the locale.")
	}
	fmt.Println("\u25b3")
}
