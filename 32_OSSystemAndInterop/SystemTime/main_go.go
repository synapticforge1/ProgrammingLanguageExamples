// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
package main

import (
	"fmt"
	"os"
)
import "time"

func main() {
	t := time.Now()
	fmt.Fprintln(os.Stderr, t)                                    // default format
	fmt.Fprintln(os.Stderr, t.Format("Mon Jan  2 15:04:05 2006")) // some custom format
	fmt.Printf("System time read: year >= 2025: %t\n", t.Year() >= 2025)
}
