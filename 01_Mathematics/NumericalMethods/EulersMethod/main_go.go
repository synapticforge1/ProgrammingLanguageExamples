// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out.
package main

import "fmt"

// fdy is a type for function f used in Euler's method.
type fdy func(float64, float64) float64

// eulerStep computes a single new value using Euler's method.
// Note that step size h is a parameter, so a variable step size
// could be used.
func eulerStep(f fdy, x, y, h float64) float64 {
	return y + h*f(x, y)
}

// Definition of cooling rate.  Note that this has general utility and
// is not specific to use in Euler's method.

// newCoolingRate returns a function that computes cooling rate
// for a given cooling rate constant k.
func newCoolingRate(k float64) func(float64) float64 {
	return func(deltaTemp float64) float64 {
		return -k * deltaTemp
	}
}

// newCoolingRateDy returns a function of the kind needed for Euler's method.
// That is, a function representing dy(x, y(x)).
//
// Parameters to newCoolingRateDy are cooling constant k and ambient
// temperature.
func newCoolingRateDy(k, ambientTemp float64) fdy {
	crf := newCoolingRate(k)
	// note that result is dependent only on the object temperature.
	// there are no additional dependencies on time, so the x parameter
	// provided by eulerStep is unused.
	return func(_, objectTemp float64) float64 {
		return crf(objectTemp - ambientTemp)
	}
}

func main() {
	k := .07
	tempRoom := 20.
	tempObject := 100.
	fcr := newCoolingRateDy(k, tempRoom)
	deltaTime := 10.
	temp := tempObject
	for time := 0.; time <= 100; time += deltaTime {
		fmt.Printf("%6.3f %6.3f\n", time, temp)
		temp = eulerStep(fcr, time, temp, deltaTime)
	}
}
