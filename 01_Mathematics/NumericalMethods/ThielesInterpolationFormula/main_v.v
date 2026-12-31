// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
// Thiele's interpolation formula in V.
// Builds the 32-row table of sin, cos and tan for x = 0, 0.05,
// ..., 1.55, then inverts each trig function by Thiele-interpolating
// x as a function of the trig value (reciprocal differences of the
// swapped table). The three classical identities 6 asin(1/2) =
// 3 acos(1/2) = 4 atan(1) = pi serve as the demonstration; because
// Thiele's continued fraction through all 32 points reproduces the
// table exactly, the printed values measure interpolation quality.
import math

struct Thiele {
	xs []f64
	ys []f64
	rho [][]f64 // rho[i][k]: k-th reciprocal difference starting at i
}

fn build_thiele(xs []f64, ys []f64) Thiele {
	n := xs.len
	mut rho := [][]f64{len: n, init: []f64{len: n}}
	for i in 0 .. n {
		rho[i][0] = ys[i]
	}
	for i in 0 .. n - 1 {
		rho[i][1] = (xs[i] - xs[i + 1]) / (ys[i] - ys[i + 1])
	}
	for k in 2 .. n {
		for i in 0 .. n - k {
			rho[i][k] = (xs[i] - xs[i + k]) / (rho[i][k - 1] - rho[i + 1][k - 1]) +
				rho[i + 1][k - 2]
		}
	}
	return Thiele{
		xs: xs
		ys: ys
		rho: rho
	}
}

fn (t Thiele) eval(x f64) f64 {
	n := t.xs.len
	mut frac := 0.0
	for k := n - 1; k >= 1; k-- {
		correction := if k >= 2 { t.rho[0][k - 2] } else { 0.0 }
		frac = (x - t.xs[k - 1]) / (t.rho[0][k] - correction + frac)
	}
	return t.ys[0] + frac
}

fn main() {
	mut xs := []f64{}
	mut sins := []f64{}
	mut coss := []f64{}
	mut tans := []f64{}
	for i in 0 .. 32 {
		x := f64(i) * 0.05
		xs << x
		sins << math.sin(x)
		coss << math.cos(x)
		tans << math.tan(x)
	}
	asin_interp := build_thiele(sins, xs)
	acos_interp := build_thiele(coss, xs)
	atan_interp := build_thiele(tans, xs)
	v1 := 6.0 * asin_interp.eval(0.5)
	v2 := 3.0 * acos_interp.eval(0.5)
	v3 := 4.0 * atan_interp.eval(1.0)
	println('${v1:.10f}')
	println('${v2:.10f}')
	println('${v3:.10f}')
}
