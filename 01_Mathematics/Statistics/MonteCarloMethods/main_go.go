// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
package main

import "fmt"

const m = 2147483647

var state int64 = 1

func coordinate() int64 {
	state = state * 48271 % m
	return 2*state - m //range -1 to 1, in units of 1/m
}

func getPi(numThrows int) float64 {
	inCircle := 0
	for i := 0; i < numThrows; i++ {
		//a square with a side of length 2 centered at 0 has
		//x and y range of -1 to 1
		randX := coordinate()
		randY := coordinate()
		//square of the distance from (0,0) = (x-0)^2+(y-0)^2
		dist2 := randX*randX + randY*randY
		if dist2 < m*m { //circle with diameter of 2 has radius of 1
			inCircle++
		}
	}
	return 4 * float64(inCircle) / float64(numThrows)
}

func main() {
	fmt.Printf("%.7f\n", getPi(1000))
	fmt.Printf("%.7f\n", getPi(1000000))
	fmt.Printf("%.7f\n", getPi(10000000))
}
