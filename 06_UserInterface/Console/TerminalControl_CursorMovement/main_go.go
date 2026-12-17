// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (D65: the rest of the movements, no pauses). See ATTRIBUTION.md.
package main

import (
    "fmt"
)

func main() {
    fmt.Print("\033[2J\033[10;10H") // clear screen, move to an initial position
    fmt.Print("\033[1D") // left
    fmt.Print("\033[1C") // right
    fmt.Print("\033[1A") // up
    fmt.Print("\033[1B") // down
    fmt.Print("\033[1G") // beginning of line
    fmt.Print("\033[80G") // end of line (fallback width 80, D65)
    fmt.Print("\033[H") // top left
    fmt.Print("\033[24;80H") // bottom right (fallback 80 x 24, D65)
    fmt.Println()
}
