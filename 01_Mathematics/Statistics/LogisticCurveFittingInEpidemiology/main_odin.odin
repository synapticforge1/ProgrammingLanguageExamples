// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

K :: 7.8e9
n0 :: 27
actual := [?]f64 {
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652,
}

f :: proc(r: f64) -> f64 {
	sq: f64 = 0
	for count, i in actual {
		eri := math.exp(r * f64(i))
		guess := (n0 * eri) / (1 + n0 * (eri - 1) / K)
		diff := guess - count
		sq += diff * diff
	}
	return sq
}

solve :: proc(fn: proc(_: f64) -> f64, start: f64 = 0.5, epsilon: f64 = 0) -> f64 {
	guess := start
	delta := guess if guess != 0 else 1
	f0 := fn(guess)
	factor: f64 = 2
	for ; delta > epsilon && guess != guess - delta; delta *= factor {
		nf := fn(guess - delta)
		if nf < f0 {
			f0 = nf
			guess -= delta
		} else {
			nf = fn(guess + delta)
			if nf < f0 {
				f0 = nf
				guess += delta
			} else {
				factor = 0.5
			}
		}
	}
	return guess
}

// the variance of the residuals, f(r) / (len - 1), divided by the sum of the squared slopes d guess / d r
covariance :: proc(r: f64) -> f64 {
	slopes: f64 = 0
	for i in 0 ..< len(actual) {
		eri := math.exp(r * f64(i))
		denom := 1 + n0 * (eri - 1) / K
		slope := n0 * f64(i) * eri * (1 - n0 / K) / (denom * denom)
		slopes += slope * slope
	}
	return f(r) / f64(len(actual) - 1) / slopes
}

main :: proc() {
	r := solve(f)
	R0 := math.exp(12 * r)
	fmt.printfln("The r for the world Covid-19 data is: [%.8f] , with covariance of [[%.3e]]", r, covariance(r))
	fmt.printfln("The calculated R0 is then [%.7f]", R0)
}
