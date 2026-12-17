// Rosetta Code: Terminal control/Ringing the terminal bell - https://rosettacode.org/wiki/Terminal_control/Ringing_the_terminal_bell
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	fmt.print("\a\n")
}
