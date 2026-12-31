// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strings"

MAXN :: 9
Coef :: [MAXN + 1][MAXN + 1]f64 // [n][i]: coefficient of x^i in the Legendre polynomial of degree n

lege_coef :: proc(N: int) -> (lcoef: Coef) {
	lcoef[0][0] = 1
	lcoef[1][1] = 1
	for n in 2 ..= N {
		d := f64(n)
		lcoef[n][0] = -(d - 1) * lcoef[n - 2][0] / d
		for i in 1 ..= n {
			lcoef[n][i] = ((2 * d - 1) * lcoef[n - 1][i - 1] - (d - 1) * lcoef[n - 2][i]) / d
		}
	}
	return
}

lege_eval :: proc(lcoef: ^Coef, n: int, x: f64) -> f64 {
	s := lcoef[n][n]
	for i := n; i > 0; i -= 1 {
		s = s * x + lcoef[n][i - 1]
	}
	return s
}

lege_diff :: proc(lcoef: ^Coef, n: int, x: f64) -> f64 {
	return f64(n) * (x * lege_eval(lcoef, n, x) - lege_eval(lcoef, n - 1, x)) / (x * x - 1)
}

lege_roots :: proc(N: int) -> (lroots, weight: [MAXN]f64) {
	lcoef := lege_coef(N)
	for i in 1 ..= N {
		x := math.cos(math.PI * (f64(i) - 0.25) / (f64(N) + 0.5))
		// Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
		for {
			x1 := x
			x -= lege_eval(&lcoef, N, x) / lege_diff(&lcoef, N, x)
			if abs(x - x1) <= 1e-14 {break}
		}
		lroots[i - 1] = x

		d := lege_diff(&lcoef, N, x)
		weight[i - 1] = 2 / ((1 - x * x) * d * d)
	}
	return
}

lege_inte :: proc(f: proc(x: f64) -> f64, a, b: f64, N: int) -> f64 {
	lroots, weight := lege_roots(N)
	c1 := (b - a) / 2
	c2 := (b + a) / 2
	sum: f64 = 0
	for i in 0 ..< N {
		sum += weight[i] * f(c1 * lroots[i] + c2)
	}
	return c1 * sum
}

main :: proc() {
	for n in 3 ..= MAXN {
		v := lege_inte(proc(x: f64) -> f64 {return math.exp(x)}, -3, 3, n)
		// 8 decimals are 10 significant digits here; the trailing zeros go
		fmt.printfln("%d   %s", n, strings.trim_right(fmt.tprintf("%.8f", v), "0"))
	}
}
