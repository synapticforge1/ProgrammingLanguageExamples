// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for V 0.5.3 (k is a float because 7800000000 overflows an untyped constant, and ${r} replaces $r in strings). See ATTRIBUTION.md.
// The covariance of r, as in main_py.py, is added; it is printed with 4 significant digits, which every optimiser reaches.
import math

const k = 7.8e9 // approx world population
const n0 = 27.0 // number of cases at day 0
const y = [
    27.0, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652
]

fn f(r f64) f64 {
	mut sq := 0.0
	for i in 0 .. y.len {
		eri := math.exp(r * f64(i))
		dst := (n0 * eri) / (1 + n0 * (eri - 1) / k) - y[i]
		sq = sq + dst * dst
	}
	return sq
}

fn solve(fu fn (f64) f64, g f64, epsilon int) f64 {
	mut guess := g
	mut f0 := fu(guess)
	mut delta := guess
	mut factor := 2.0
	for delta > epsilon {
		mut nf := fu(guess - delta)
		if nf < f0 {
			f0 = nf
			guess -= delta
		} else {
			nf = fu(guess + delta)
			if nf < f0 {
				f0 = nf
				guess += delta
			} else {
				factor = 0.5
			}
		}
		delta *= factor
	}
	return guess
}

// the variance of the residuals, f(r) / (len - 1), divided by the sum of the squared slopes d dst / d r
fn covariance(r f64) f64 {
	mut slopes := 0.0
	for i in 0 .. y.len {
		eri := math.exp(r * f64(i))
		denom := 1 + n0 * (eri - 1) / k
		slope := n0 * f64(i) * eri * (1 - n0 / k) / (denom * denom)
		slopes += slope * slope
	}
	return f(r) / f64(y.len - 1) / slopes
}

fn main() {
	r := solve(f, 0.5, 0)
	r0 := math.exp(12 * r)
	println('The r for the world Covid-19 data is: [${r:.8f}] , with covariance of [[${covariance(r):.3e}]]')
	println('The calculated R0 is then [${r0:.7f}]')
}
