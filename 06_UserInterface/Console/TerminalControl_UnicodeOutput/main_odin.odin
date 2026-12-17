// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	loc := ""
	for name in ([]string{"LC_ALL", "LC_CTYPE", "LANG"}) {
		v := os.get_env(name, context.allocator)
		if len(v) > 0 {
			loc = v
			break
		}
	}
	if !strings.contains(strings.to_upper(loc), "UTF") {
		fmt.eprintln("Unicode support is not announced by the locale.")
	}
	fmt.println("\u25b3")
}
