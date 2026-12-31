// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: show prints like main_py.py and no longer prints the RC "verified" flag (main_py.py asserts the root instead).
// Tonelli-Shanks algorithm in V.
// Solves x^2 = n (mod p) for odd prime p over big integers, exactly
// as the task's pseudocode: Legendre symbol check, factor p - 1 as
// q * 2^s, the p = 3 (mod 4) shortcut, then the main loop with a
// quadratic non-residue z.
import math.big

fn bi(v i64) big.Integer {
	return big.integer_from_i64(v)
}

fn zero() big.Integer {
	return bi(0)
}

fn one() big.Integer {
	return bi(1)
}

fn two() big.Integer {
	return bi(2)
}

fn eq(a big.Integer, b big.Integer) bool {
	return (a - b).str() == '0'
}

fn mod_pow(a big.Integer, e big.Integer, m big.Integer) big.Integer {
	r := a.big_mod_pow(e, m) or { zero() }
	return r
}

// Legendre symbol (a|p) in {-1, 0, 1} returned as int.
fn legendre(a big.Integer, p big.Integer) int {
	v := mod_pow(a, (p - one()) / two(), p)
	if eq(v, zero()) {
		return 0
	}
	if eq(v, one()) {
		return 1
	}
	return -1
}

// Returns the two roots, or none if n is a non-residue.
fn tonelli_shanks(n big.Integer, p big.Integer) (big.Integer, big.Integer, bool) {
	if legendre(n, p) != 1 {
		if eq(n % p, zero()) {
			return zero(), zero(), true
		}
		return zero(), zero(), false
	}
	mut q := p - one()
	mut s := 0
	for eq(q % two(), zero()) {
		q /= two()
		s++
	}
	if s == 1 {
		r := mod_pow(n, (p + one()) / bi(4), p)
		return r, p - r, true
	}
	mut z := two()
	for legendre(z, p) != -1 {
		z += one()
	}
	mut c := mod_pow(z, q, p)
	mut r := mod_pow(n, (q + one()) / two(), p)
	mut t := mod_pow(n, q, p)
	mut m := s
	for !eq(t, one()) {
		mut t2 := (t * t) % p
		mut i := 1
		for !eq(t2, one()) {
			t2 = (t2 * t2) % p
			i++
		}
		mut b := c
		for _ in 0 .. m - i - 1 {
			b = (b * b) % p
		}
		r = (r * b) % p
		c = (b * b) % p
		t = (t * c) % p
		m = i
	}
	return r, p - r, true
}

fn show(n_str string, p_str string) {
	n := big.integer_from_string(n_str) or { zero() }
	p := big.integer_from_string(p_str) or { zero() }
	r1, r2, ok := tonelli_shanks(n, p)
	println('n = ${n_str} p = ${p_str}')
	if !ok {
		println('\t  no solution exists')
		return
	}
	println('\t  roots : ${r1.str()} ${r2.str()}')
}

fn main() {
	show('10', '13')
	show('56', '101')
	show('1030', '10009')
	show('44402', '100049')
	show('665820697', '1000000009')
	show('881398088036', '1000000000039')
	show('41660815127637347468140745042827704103445750172002', '100000000000000000000000000000000000000000000000577')
}
