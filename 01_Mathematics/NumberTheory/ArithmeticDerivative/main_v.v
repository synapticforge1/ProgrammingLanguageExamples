// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format; the RC code stops at 100 (V's int is 32 bits), so the stretch task uses the double-precision D of main_py.py (prime_factors and D, below), printed with the C library's %.0f. See ATTRIBUTION.md.
#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

fn lagarias(nir int) int {
	if nir < 0 {
		return -lagarias(-nir)
	}
	if nir == 0 || nir == 1 {
		return 0
	}
	mut fir := 2
	for fir <= nir && nir % fir != 0 {
		fir += 1
	}
	qir := nir / fir
	if qir == 1 {
		return 1
	}
	return qir * lagarias(fir) + fir * lagarias(qir)
}

fn prime_factors(n0 u64) []u64 {
	mut n := n0
	mut factors := []u64{}
	if n < 2 {
		return factors
	}
	inc := [u64(4), 2, 4, 2, 4, 6, 2, 6]
	for n % 2 == 0 {
		factors << u64(2)
		n /= 2
	}
	for n % 3 == 0 {
		factors << u64(3)
		n /= 3
	}
	for n % 5 == 0 {
		factors << u64(5)
		n /= 5
	}
	mut k := u64(7)
	mut i := 0
	for k * k <= n {
		if n % k == 0 {
			factors << k
			n /= k
		} else {
			k += inc[i]
			i = (i + 1) % 8
		}
	}
	if n > 1 {
		factors << n
	}
	return factors
}

fn big_d(n f64) f64 {
	if n < 0 {
		return -big_d(-n)
	}
	if n < 2 {
		return 0
	}
	mut factors := []u64{}
	if n < 1e19 {
		factors = prime_factors(u64(n))
	} else {
		g := u64(n / 100)
		factors = prime_factors(g)
		factors << [u64(2), 2, 5, 5]
	}
	if factors.len == 1 {
		return 1
	}
	if factors.len == 2 {
		return f64(factors[0] + factors[1])
	}
	first := f64(factors[0])
	d := n / first
	return big_d(d) * first + d
}

fn whole(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.0f', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	return s
}

fn main() {
	mut col := 0
	for nal in -99 .. 101 {
		print('${lagarias(nal):4} ')
		col++
		if col % 10 == 0 {
			println('')
		}
	}
	println('')
	mut pow := 1.0
	for m in 1 .. 21 {
		pow *= 10
		println('D(10^${m:2}) / 7 = ${whole(big_d(pow) / 7)}')
	}
}
