// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// core:math/big does the big-number work (modular exponentiation by square-and-multiply with big.int_mulmod).
package main

import "core:fmt"
import "core:math/big"

powmod :: proc(res, base, exp, mod: ^big.Int) {
	b, ex := &big.Int{}, &big.Int{}
	defer big.destroy(b, ex)
	big.int_set_from_integer(res, 1)
	big.int_mod(b, base, mod)
	big.int_copy(ex, exp)
	for {
		zero, _ := big.is_zero(ex)
		if zero do break
		odd, _ := big.int_bitfield_extract_single(ex, 0)
		if odd == 1 do big.int_mulmod(res, res, b, mod)
		big.int_mulmod(b, b, b, mod)
		big.int_shr(ex, ex, 1)
	}
}

// Legendre symbol: a^((p-1)/2) mod p, left in out
legendre :: proc(out, a, p: ^big.Int) {
	e := &big.Int{}
	defer big.destroy(e)
	big.int_sub_digit(e, p, 1)
	big.int_shr(e, e, 1)
	powmod(out, a, e, p)
}

tonelli :: proc(r, n, p: ^big.Int) -> bool {
	q, c, t, z, b, t2, tmp, pm1 := &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}
	defer big.destroy(q, c, t, z, b, t2, tmp, pm1)
	big.int_sub_digit(pm1, p, 1)

	legendre(tmp, n, p)
	if eq, _ := big.int_equals_digit(tmp, 1); !eq {
		return false
	}
	big.int_copy(q, pm1)
	s := 0
	for {
		odd, _ := big.int_bitfield_extract_single(q, 0)
		if odd == 1 do break
		big.int_shr(q, q, 1)
		s += 1
	}
	e := &big.Int{}
	defer big.destroy(e)
	if s == 1 {
		big.int_add_digit(e, p, 1)
		big.int_shr(e, e, 2)
		powmod(r, n, e, p)
		return true
	}
	big.int_set_from_integer(z, 2)
	for {
		legendre(tmp, z, p)
		if same, _ := big.int_compare(tmp, pm1); same == 0 do break
		big.int_add_digit(z, z, 1)
	}
	powmod(c, z, q, p)
	big.int_add_digit(e, q, 1)
	big.int_shr(e, e, 1)
	powmod(r, n, e, p)
	powmod(t, n, q, p)
	m := s
	for {
		if one, _ := big.int_equals_digit(t, 1); one do break
		// lowest i, 0 < i < m, with t^(2^i) = 1
		big.int_mulmod(t2, t, t, p)
		i := 1
		for i < m {
			if one, _ := big.int_equals_digit(t2, 1); one do break
			big.int_mulmod(t2, t2, t2, p)
			i += 1
		}
		// b = c^(2^(m - i - 1))
		big.int_copy(b, c)
		for _ in 0 ..< m - i - 1 {
			big.int_mulmod(b, b, b, p)
		}
		big.int_mulmod(r, r, b, p)
		big.int_mulmod(c, b, b, p)
		big.int_mulmod(t, t, c, p)
		m = i
	}
	return true
}

show :: proc(ns, ps: string) {
	n, p, r, other := &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}
	defer big.destroy(n, p, r, other)
	big.int_atoi(n, ns, 10)
	big.int_atoi(p, ps, 10)
	fmt.printf("n = %s p = %s\n", ns, ps)
	if !tonelli(r, n, p) {
		fmt.println("\t  no solution exists")
		return
	}
	big.int_sub(other, p, r)
	rs, _ := big.int_itoa_string(r, 10)
	os_, _ := big.int_itoa_string(other, 10)
	defer delete(rs)
	defer delete(os_)
	fmt.printf("\t  roots : %s %s\n", rs, os_)
}

main :: proc() {
	show("10", "13")
	show("56", "101")
	show("1030", "10009")
	show("44402", "100049")
	show("665820697", "1000000009")
	show("881398088036", "1000000000039")
	show("41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577")
}
