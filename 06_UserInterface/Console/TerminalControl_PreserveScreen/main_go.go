// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Adapted from the Rosetta Code Go solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
package main

import (
    "fmt"
)

func main() {
    fmt.Print("\033[?1049h\033[H\n")
    fmt.Println("Alternate buffer!")
    for i := 5; i > 0; i-- {
        fmt.Printf("Going back in: %d\n", i)
    }
    fmt.Print("\033[?1049l\n")
}
