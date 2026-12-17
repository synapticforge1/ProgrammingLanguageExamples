// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	fmt.print("\x1b[?1049h\x1b[H\n")
	fmt.print("Alternate buffer!\n")
	for i := 5; i > 0; i -= 1 {
		fmt.printf("Going back in: %d\n", i)
	}
	fmt.print("\x1b[?1049l\n")
}
