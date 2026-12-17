// Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (no screen clear). See ATTRIBUTION.md.
package main

import "fmt"

func main() {
    fmt.Println("\033[6;3HHello")
}
