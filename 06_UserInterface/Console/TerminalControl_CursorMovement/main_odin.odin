// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

MAXX :: 80 // fallback screen size (D65)
MAXY :: 24

main :: proc() {
	fmt.print("\x1b[2J\x1b[10;10H") // clear screen, move to an initial position
	fmt.print("\x1b[1D")            // left
	fmt.print("\x1b[1C")            // right
	fmt.print("\x1b[1A")            // up
	fmt.print("\x1b[1B")            // down
	fmt.print("\x1b[1G")            // beginning of line
	fmt.printf("\x1b[%dG", MAXX)    // end of line
	fmt.print("\x1b[H")             // top left
	fmt.printf("\x1b[%d;%dH", MAXY, MAXX) // bottom right
	fmt.println()
}
