// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used doubles (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
// (the backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with math/big) and the 50 digits come from one long division, rounded half to even.
package main

import (
	"fmt"
	"math/big"
	"strings"
)

type cfunc func(n int) (int64, int64)

func calc(f cfunc, n int) string {
	p := big.NewInt(0)
	q := big.NewInt(1)
	for ni := n; ni >= 1; ni-- {
		a, b := f(ni)
		np := new(big.Int).Mul(big.NewInt(b), q)
		q = new(big.Int).Add(new(big.Int).Mul(big.NewInt(a), q), p)
		p = np
	}
	a0, _ := f(0)
	r := new(big.Int).Add(new(big.Int).Mul(big.NewInt(a0), q), p)
	r.Mul(r, new(big.Int).Exp(big.NewInt(10), big.NewInt(50), nil))
	quo, rem := new(big.Int).QuoRem(r, q, new(big.Int))
	c := rem.Lsh(rem, 1).Cmp(q)
	if c > 0 || (c == 0 && quo.Bit(0) == 1) {
		quo.Add(quo, big.NewInt(1))
	}
	s := quo.String()
	if len(s) < 51 {
		s = strings.Repeat("0", 51-len(s)) + s
	}
	return s[:len(s)-50] + "." + s[len(s)-50:]
}

func main() {
	fs := []cfunc{
		func(n int) (int64, int64) {
			if n > 0 {
				return 2, 1
			}
			return 1, 1
		},
		func(n int) (int64, int64) {
			if n > 1 {
				return int64(n), int64(n - 1)
			}
			if n > 0 {
				return int64(n), 1
			}
			return 2, 1
		},
		func(n int) (int64, int64) {
			if n > 0 {
				return 6, int64((2*n - 1) * (2*n - 1))
			}
			return 3, 1
		},
	}
	names := []string{"sqrt(2) ~ ", "e       ~ ", "pi      ~ "}
	for i, f := range fs {
		fmt.Println(names[i] + calc(f, 200))
	}
}
