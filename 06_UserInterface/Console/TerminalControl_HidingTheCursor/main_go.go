// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to D65 (no sleeps). See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	fmt.Print("\033[?25l\n") // hide
	fmt.Print("\033[?25h\n") // show
}
