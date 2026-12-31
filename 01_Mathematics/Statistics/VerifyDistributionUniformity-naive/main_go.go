// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
package main

import "fmt"

const m = 2147483647

var state int64 = 1

// "given"
func dice5() int {
	state = state * 48271 % m
	return int(state*5/m) + 1
}

// function specified by task "Verify distribution uniformity/Naive"
//
// Parameter "f" is expected to return a random integer in the range 1..n.
// (Values out of range will cause an unceremonious crash.)
// "Max" is returned as an "indication of distribution achieved."
// It is the maximum delta observed from the count representing a perfectly
// uniform distribution.
// Also returned is a boolean, true if "max" is not more than threshold
// parameter "delta," given in percent of the expected count.
func distCheck(f func() int, n int,
	repeats int, delta float64) (max int, flatEnough bool) {
	count := make([]int, n)
	for i := 0; i < repeats; i++ {
		count[f()-1]++
	}
	expected := repeats / n
	maxError := int(float64(expected) * delta / 100)
	fmt.Printf("Repetitions = %d, Expected = %d\n", repeats, expected)
	fmt.Printf("Tolerance = %g%%, Max Error = %d\n\n", delta, maxError)
	fmt.Println("Integer   Occurrences   Error  Acceptable")
	for i, c := range count {
		err := c - expected
		if err < 0 {
			err = -err
		}
		if err > max {
			max = err
		}
		fmt.Printf("  %d        %5d      %5d     %s\n", i+1, c, err, yesNo(err <= maxError))
	}
	return max, max <= maxError
}

func yesNo(b bool) string {
	if b {
		return "Yes"
	}
	return "No"
}

func main() {
	_, flatEnough := distCheck(dice5, 5, 1000000, 0.5)
	fmt.Println("\nAcceptable overall:", yesNo(flatEnough))
	fmt.Println()
	_, flatEnough = distCheck(dice5, 5, 100000, 0.5)
	fmt.Println("\nAcceptable overall:", yesNo(flatEnough))
}
