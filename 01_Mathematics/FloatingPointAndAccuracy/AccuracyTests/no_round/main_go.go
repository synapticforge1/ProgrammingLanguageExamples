// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
package main

import "fmt"

func show(first, last int) {
	// Note (Go): constants are exact until they are stored, so fmt.Println(0.1 + 0.2) prints 0.3, while two float64
	// variables give 0.30000000000000004. The division here uses variables.
	divisor := 9.0
	for n := first; n <= last; n++ {
		fmt.Println(float64(n) / divisor)
	}
}

func main() {
	show(1, 18)
	show(56998, 57006)
}
