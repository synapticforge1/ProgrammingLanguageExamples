// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
package main

import "core:fmt"

N :: 128
BASE :: i64(1000000000)
Big :: [N]i64
Frac :: struct { a, b: i64 }

mul_small :: proc(x: Big, k: i64) -> Big {
	r: Big
	c: i64 = 0
	for i in 0 ..< N {
		v := x[i] * k + c
		r[i] = v % BASE
		c = v / BASE
	}
	return r
}

add :: proc(x, y: Big) -> Big {
	r: Big
	c: i64 = 0
	for i in 0 ..< N {
		v := x[i] + y[i] + c
		r[i] = v % BASE
		c = v / BASE
	}
	return r
}

cmp :: proc(x, y: Big) -> int {
	for i := N - 1; i >= 0; i -= 1 {
		if x[i] != y[i] {
			return -1 if x[i] < y[i] else 1
		}
	}
	return 0
}

sub :: proc(x: ^Big, y: Big) {
	borrow: i64 = 0
	for i in 0 ..< N {
		v := x[i] - y[i] - borrow
		if v < 0 {
			v += BASE
			borrow = 1
		} else {
			borrow = 0
		}
		x[i] = v
	}
}

sqrt2 :: proc(n: i64) -> Frac {
	return Frac{2 if n > 0 else 1, 1}
}

napier :: proc(n: i64) -> Frac {
	return Frac{n if n > 0 else 2, n - 1 if n > 1 else 1}
}

pi :: proc(n: i64) -> Frac {
	return Frac{6 if n > 0 else 3, (2 * n - 1) * (2 * n - 1)}
}

calc :: proc(name: string, f: proc(n: i64) -> Frac, n: i64) {
	p: Big
	q: Big
	q[0] = 1
	for ni := n; ni >= 1; ni -= 1 {
		c := f(ni)
		np := mul_small(q, c.b)
		q = add(mul_small(q, c.a), p)
		p = np
	}
	r := add(mul_small(q, f(0).a), p)
	digits: [51]int
	for k in 0 ..< 51 {
		if k > 0 {
			r = mul_small(r, 10)
		}
		dg := 0
		for cmp(r, q) >= 0 {
			sub(&r, q)
			dg += 1
		}
		digits[k] = dg
	}
	c := cmp(mul_small(r, 2), q)
	if c > 0 || (c == 0 && digits[50] % 2 == 1) {
		for k := 50; k >= 0; k -= 1 {
			digits[k] += 1
			if digits[k] < 10 {
				break
			}
			digits[k] = 0
		}
	}
	fmt.printf("%s%d.", name, digits[0])
	for k in 1 ..< 51 {
		fmt.printf("%d", digits[k])
	}
	fmt.printf("\n")
}

main :: proc() {
	calc("sqrt(2) ~ ", sqrt2, 200)
	calc("e       ~ ", napier, 200)
	calc("pi      ~ ", pi, 200)
}
