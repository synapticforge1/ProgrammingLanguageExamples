// Rosetta Code: Terminal control/Inverse video - https://rosettacode.org/wiki/Terminal_control/Inverse_video
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
    fmt.Println("\033[7mReversed\033[m Normal")
}
