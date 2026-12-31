// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
package main

import (
	"fmt"
	"math/big"
	"strings"
)

func main() {
	sequence()
	bank()
	rump()
}

func sequence() {
	// exact computations using big.Rat
	var v, v1 big.Rat
	v1.SetInt64(2)
	v.SetInt64(-4)
	n := 2
	c111 := big.NewRat(111, 1)
	c1130 := big.NewRat(1130, 1)
	c3000 := big.NewRat(3000, 1)
	var t2, t3 big.Rat
	r := func() (vn big.Rat) {
		vn.Add(vn.Sub(c111, t2.Quo(c1130, &v)), t3.Quo(c3000, t3.Mul(&v, &v1)))
		return
	}
	for _, x := range []int{3, 4, 5, 6, 7, 8, 20, 30, 50, 100} {
		for ; n < x; n++ {
			v1, v = v, r()
		}
		fmt.Printf("%4d -> %s\n", n, v.FloatString(16))
	}
	fmt.Println()
}

const eStr = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"

func pow10(n int) *big.Int {
	return new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(n)), nil)
}

// round500 rounds the decimal m / 10^s to 500 significant digits, half to even.
func round500(m *big.Int, s int) (*big.Int, int) {
	for {
		mag := new(big.Int).Abs(m)
		d := len(mag.String())
		if d <= 500 {
			return m, s
		}
		k := d - 500
		p := pow10(k)
		q, r := new(big.Int).QuoRem(mag, p, new(big.Int))
		c := r.Lsh(r, 1).Cmp(p)
		if c > 0 || (c == 0 && q.Bit(0) == 1) {
			q.Add(q, big.NewInt(1))
		}
		if m.Sign() < 0 {
			q.Neg(q)
		}
		m, s = q, s-k
	}
}

// balance returns the account balance after the given number of years as m / 10^s.
func balance(years int) (*big.Int, int) {
	digits := strings.Replace(eStr, ".", "", 1)
	m, _ := new(big.Int).SetString(digits, 10)
	s := len(digits) - 1
	m.Sub(m, pow10(s))
	m, s = round500(m, s)
	for y := 1; y <= years; y++ {
		m.Mul(m, big.NewInt(int64(y)))
		m, s = round500(m, s)
		m.Sub(m, pow10(s))
		m, s = round500(m, s)
	}
	return m, s
}

// fixed16 prints m / 10^s with 16 decimals, half up.
func fixed16(m *big.Int, s int) string {
	p := pow10(s - 16)
	q := new(big.Int).Abs(m)
	q.Lsh(q, 1)
	q.Add(q, p)
	q.Quo(q, new(big.Int).Lsh(p, 1))
	t := q.String()
	for len(t) < 17 {
		t = "0" + t
	}
	sign := ""
	if m.Sign() < 0 && q.Sign() != 0 {
		sign = "-"
	}
	return sign + t[:len(t)-16] + "." + t[len(t)-16:]
}

func bank() {
	m, s := balance(25)
	fmt.Printf("Bank balance after 25 years =  %s\n\n", fixed16(m, s))
	for year := 200; year <= 255; year += 5 {
		m, s := balance(year)
		fmt.Printf("%d -> %s\n", year, fixed16(m, s))
	}
	fmt.Println()
}

func rump() {
	a, b := 77617., 33096.
	fmt.Printf("rump(%g, %g) =  %s\n", a, b, f(a, b).Text('f', 16))
}

func f(a, b float64) *big.Float {
	// computations done with big.Float with enough precision to give
	// a correct answer.
	fp := func(x float64) *big.Float { return big.NewFloat(x).SetPrec(128) }
	a1 := fp(a)
	b1 := fp(b)
	a2 := new(big.Float).Mul(a1, a1)
	b2 := new(big.Float).Mul(b1, b1)
	b4 := new(big.Float).Mul(b2, b2)
	b6 := new(big.Float).Mul(b2, b4)
	b8 := new(big.Float).Mul(b4, b4)
	two := fp(2)
	t1 := fp(333.75)
	t1.Mul(t1, b6)
	t21 := fp(11)
	t21.Mul(t21.Mul(t21, a2), b2)
	t23 := fp(121)
	t23.Mul(t23, b4)
	t2 := new(big.Float).Sub(t21, b6)
	t2.Mul(a2, t2.Sub(t2.Sub(t2, t23), two))
	t3 := fp(5.5)
	t3.Mul(t3, b8)
	t4 := new(big.Float).Mul(two, b1)
	t4.Quo(a1, t4)
	s := new(big.Float).Add(t1, t2)
	return s.Add(s.Add(s, t3), t4)
}
