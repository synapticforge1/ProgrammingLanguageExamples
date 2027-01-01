// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
package main

import (
	"fmt"
	"os"
)
import "time"

func main() {
	t := time.Now().UTC()
	fmt.Fprintln(os.Stderr, t.Format("2006-01-02 15:04:05 MST"))
	fmt.Printf("System time read: year >= 2025: %t\n", t.Year() >= 2025)
}
