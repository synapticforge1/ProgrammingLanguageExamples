// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used f64 and 30 terms; the shared output has 50 decimals from 200 terms, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
module main

const n_limbs = 128
const base = i64(1000000000)

struct Frac {
	a i64
	b i64
}

fn from_int(v i64) []i64 {
	mut r := []i64{len: n_limbs}
	r[0] = v
	return r
}

fn mul_small(x []i64, k i64) []i64 {
	mut r := []i64{len: n_limbs}
	mut c := i64(0)
	for i in 0 .. n_limbs {
		v := x[i] * k + c
		r[i] = v % base
		c = v / base
	}
	return r
}

fn add(x []i64, y []i64) []i64 {
	mut r := []i64{len: n_limbs}
	mut c := i64(0)
	for i in 0 .. n_limbs {
		v := x[i] + y[i] + c
		r[i] = v % base
		c = v / base
	}
	return r
}

fn cmp(x []i64, y []i64) int {
	for i := n_limbs - 1; i >= 0; i-- {
		if x[i] != y[i] {
			return if x[i] < y[i] { -1 } else { 1 }
		}
	}
	return 0
}

fn sub(mut x []i64, y []i64) {
	mut borrow := i64(0)
	for i in 0 .. n_limbs {
		mut v := x[i] - y[i] - borrow
		if v < 0 {
			v += base
			borrow = 1
		} else {
			borrow = 0
		}
		x[i] = v
	}
}

fn sqrt2(n int) Frac {
	return Frac{if n > 0 { 2 } else { 1 }, 1}
}

fn napier(n int) Frac {
	return Frac{if n > 0 { n } else { 2 }, if n > 1 { n - 1 } else { 1 }}
}

fn pi(n int) Frac {
	return Frac{if n > 0 { 6 } else { 3 }, i64((2 * n - 1) * (2 * n - 1))}
}

fn calc(f fn (int) Frac, n int) string {
	mut p := from_int(0)
	mut q := from_int(1)
	for ni := n; ni >= 1; ni-- {
		c := f(ni)
		np := mul_small(q, c.b)
		q = add(mul_small(q, c.a), p)
		p = np.clone()
	}
	mut r := add(mul_small(q, f(0).a), p)
	mut digits := []int{len: 51}
	for k in 0 .. 51 {
		if k > 0 {
			r = mul_small(r, 10)
		}
		mut dg := 0
		for cmp(r, q) >= 0 {
			sub(mut r, q)
			dg++
		}
		digits[k] = dg
	}
	c := cmp(mul_small(r, 2), q)
	if c > 0 || (c == 0 && digits[50] % 2 == 1) {
		for k := 50; k >= 0; k-- {
			digits[k]++
			if digits[k] < 10 {
				break
			}
			digits[k] = 0
		}
	}
	mut s := '${digits[0]}.'
	for k in 1 .. 51 {
		s += '${digits[k]}'
	}
	return s
}

fn main() {
	println('sqrt(2) ~ ${calc(sqrt2, 200)}')
	println('e       ~ ${calc(napier, 200)}')
	println('pi      ~ ${calc(pi, 200)}')
}
