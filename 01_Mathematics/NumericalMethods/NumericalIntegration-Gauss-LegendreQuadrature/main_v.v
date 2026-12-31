// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// It integrates exp(x) over [-3, 3] with 3 to 9 nodes instead of the page's sin(x) and 1/(1+x^2).
import math

// Gauss-Legendre quadrature: nodes/weights from Newton iteration on
// Legendre polynomials; integrates f over [-1, 1] (mapped to [a, b]).
fn legendre(n int, x f64) (f64, f64) {
	mut p0, mut p1 := 1.0, x
	for k in 2 .. n + 1 {
		p0, p1 = p1, ((2 * k - 1) * x * p1 - (k - 1) * p0) / k
	}
	dp := n * (x * p1 - p0) / (x * x - 1)
	return p1, dp
}

fn nodes_weights(n int) ([]f64, []f64) {
	mut xs := []f64{}
	mut ws := []f64{}
	for i in 1 .. n + 1 {
		mut x := math.cos(math.pi * (f64(i) - 0.25) / (n + 0.5))
		for _ in 0 .. 20 {
			p, dp := legendre(n, x)
			x -= p / dp
		}
		_, dp := legendre(n, x)
		xs << x
		ws << 2 / ((1 - x * x) * dp * dp)
	}
	return xs, ws
}

fn integrate(f fn (f64) f64, a f64, b f64, n int) f64 {
	xs, ws := nodes_weights(n)
	mid, half := (a + b) / 2, (b - a) / 2
	mut s := 0.0
	for i in 0 .. n {
		s += ws[i] * f(mid + half * xs[i])
	}
	return s * half
}

fn main() {
	for n in 3 .. 10 {
		v := integrate(math.exp, -3, 3, n)
		println('${n}   ${v:.10g}')
	}
}
