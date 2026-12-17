// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Adapted from the Rosetta Code Go solution (GFDL 1.3) (D65: the fmt.Print version, plus cursor-home). See ATTRIBUTION.md.
package main

import "fmt"

func main() {
    fmt.Print("\033[2J\033[H")
}
