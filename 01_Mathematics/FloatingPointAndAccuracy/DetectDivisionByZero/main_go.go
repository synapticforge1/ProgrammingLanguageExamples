// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func divCheck(x, y int) (q int, ok bool) {
	defer func() {
		recover()
	}()
	q = x / y
	return q, true
}

// show prints the quotient as a float ("0.0").
func show(x, y int) {
	if _, ok := divCheck(x, y); ok {
		s := strconv.FormatFloat(float64(x)/float64(y), 'f', -1, 64)
		if !strings.Contains(s, ".") {
			s += ".0"
		}
		fmt.Println(s)
	} else {
		fmt.Println("Attempt to divide by zero")
	}
}

func main() {
	show(0, 40)
	show(40, 0)
}
