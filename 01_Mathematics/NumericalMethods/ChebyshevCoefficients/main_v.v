// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The solution expands exp(x) on [-1, 1]; here it is cos(x) on [0, 1], so f and eval_series get x mapped from one range to the other. c[0] is already halved.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
import math

// Chebyshev coefficients: expand a function in Chebyshev polynomials
// T_k(x) on [-1, 1] via Chebyshev-Gauss quadrature nodes.
fn cheb_coeffs(f fn (f64) f64, n int) []f64 {
	mut c := []f64{len: n}
	for k in 0 .. n {
		mut s := 0.0
		for j in 0 .. n {
			x := math.cos(math.pi * (f64(j) + 0.5) / n)
			s += f(x) * math.cos(math.pi * k * (f64(j) + 0.5) / n)
		}
		c[k] = 2.0 / n * s
	}
	c[0] /= 2
	return c
}

fn eval_series(c []f64, x f64) f64 {
	mut t0, mut t1 := 1.0, x
	mut s := c[0] + c[1] * x
	for k in 2 .. c.len {
		t2 := 2 * x * t1 - t0
		s += c[k] * t2
		t0, t1 = t1, t2
	}
	return s
}

fn main() {
	// t in [-1, 1] stands for x = (t + 1) / 2 in [0, 1]
	f := fn (t f64) f64 {
		return math.cos((t + 1) / 2)
	}
	c := cheb_coeffs(f, 10)
	println('Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12')
	for i in 0 .. 21 {
		x := f64(i) / 20
		fx := math.cos(x)
		approx := eval_series(c, 2 * x - 1)
		check := if math.abs(approx - fx) < 1e-12 { 'yes' } else { 'no' }
		println('\t${x:.3f} \t${fx:.10f} \t${approx:.10f} \t${check}')
	}
}
