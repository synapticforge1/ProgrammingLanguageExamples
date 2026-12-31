// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
)

var testCases = []struct{ b1, b2 float64 }{
	{20, 45},
	{-45, 45},
	{-85, 90},
	{-95, 90},
	{-45, 125},
	{-45, 145},
	{29.4803, -88.6381},
	{-78.3251, -159.036},
	{-70099.74233810938, 29840.67437876723},
	{-165313.6666297357, 33693.9894517456},
	{1174.8380510598456, -154146.66490124757},
	{60175.77306795546, 42213.07192354373},
}

func main() {
	fmt.Println(".-------- b1 --------.-------- b2 --------.-------- db --------.")
	for _, tc := range testCases {
		fmt.Printf("| %19.11f| %19.11f| %19.11f|\n", tc.b1, tc.b2, angleDifference(tc.b2, tc.b1))
	}
}

func angleDifference(b2, b1 float64) float64 {
	return math.Mod(math.Mod(b2-b1, 360)+360+180, 360) - 180
}
