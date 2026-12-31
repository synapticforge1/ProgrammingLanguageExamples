// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
package main

import "core:fmt"
import "core:strings"

CAP :: 1200
E :: "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"

// unsigned big integer: decimal digits, least significant first, no leading zeros (len 0 is zero)
Big :: struct {
	len: int,
	d:   [CAP]u8,
}

big_of :: proc(v0: int) -> Big {
	a: Big
	v := v0
	for v > 0 {
		a.d[a.len] = u8(v % 10)
		a.len += 1
		v /= 10
	}
	return a
}

big_trim :: proc(a: ^Big) {
	for a.len > 0 && a.d[a.len - 1] == 0 {
		a.len -= 1
	}
}

big_from_str :: proc(s: string) -> Big {
	a: Big
	n := len(s)
	a.len = n
	for i in 0 ..< n {
		a.d[i] = s[n - 1 - i] - '0'
	}
	big_trim(&a)
	return a
}

big_pow10 :: proc(s: int) -> Big {
	a: Big
	a.len = s + 1
	a.d[s] = 1
	return a
}

big_mul_small :: proc(a: ^Big, k: int) {
	carry := 0
	for i in 0 ..< a.len {
		v := int(a.d[i]) * k + carry
		a.d[i] = u8(v % 10)
		carry = v / 10
	}
	for carry > 0 {
		a.d[a.len] = u8(carry % 10)
		a.len += 1
		carry /= 10
	}
}

big_cmp :: proc(a, b: ^Big) -> int {
	if a.len != b.len {
		return -1 if a.len < b.len else 1
	}
	for i := a.len - 1; i >= 0; i -= 1 {
		if a.d[i] != b.d[i] {
			return -1 if a.d[i] < b.d[i] else 1
		}
	}
	return 0
}

big_add :: proc(a, b: ^Big) {
	n := max(a.len, b.len)
	carry := 0
	for i in 0 ..< n {
		v := (int(a.d[i]) if i < a.len else 0) + (int(b.d[i]) if i < b.len else 0) + carry
		a.d[i] = u8(v % 10)
		carry = v / 10
	}
	a.len = n
	if carry != 0 {
		a.d[a.len] = u8(carry)
		a.len += 1
	}
}

// a -= b, requires a >= b
big_sub :: proc(a, b: ^Big) {
	borrow := 0
	for i in 0 ..< a.len {
		v := int(a.d[i]) - (int(b.d[i]) if i < b.len else 0) - borrow
		borrow = 1 if v < 0 else 0
		a.d[i] = u8(v + 10 if v < 0 else v)
	}
	big_trim(a)
}

// drops the k lowest digits
big_shr :: proc(a: ^Big, k: int) {
	if k >= a.len {
		a.len = 0
		return
	}
	for i in 0 ..< a.len - k {
		a.d[i] = a.d[i + k]
	}
	for i in a.len - k ..< a.len {
		a.d[i] = 0
	}
	a.len -= k
}

// num / den with 16 decimals, half up (num, den > 0)
div16 :: proc(num, den: ^Big) -> string {
	r := num^
	q0 := 0
	for big_cmp(&r, den) >= 0 {
		big_sub(&r, den)
		q0 += 1
	}
	f: [17]int
	for i in 0 ..< 17 {
		big_mul_small(&r, 10)
		dg := 0
		for big_cmp(&r, den) >= 0 {
			big_sub(&r, den)
			dg += 1
		}
		f[i] = dg
	}
	if f[16] >= 5 {
		i := 15
		for i >= 0 && f[i] == 9 {
			f[i] = 0
			i -= 1
		}
		if i >= 0 {
			f[i] += 1
		} else {
			q0 += 1
		}
	}
	sb: strings.Builder
	strings.builder_init(&sb)
	fmt.sbprintf(&sb, "%d.", q0)
	for i in 0 ..< 16 {
		strings.write_byte(&sb, u8('0' + f[i]))
	}
	return strings.to_string(sb)
}

pathological_series :: proc() {
	// v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
	// (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
	m := new([101]Big)
	m[2] = big_of(8)
	m[3] = big_of(148)
	m[4] = big_of(1388)
	for k in 4 ..< 100 {
		t := m[k - 2]
		big_mul_small(&t, 3000)
		m[k + 1] = m[k]
		big_mul_small(&m[k + 1], 111)
		big_add(&m[k + 1], &t)
		t = m[k - 1]
		big_mul_small(&t, 1130)
		big_sub(&m[k + 1], &t)
	}
	shown := [?]int{3, 4, 5, 6, 7, 8, 20, 30, 50, 100}
	for n in shown {
		fmt.printfln("%4d -> %s", n, div16(&m[n], &m[n - 1]))
	}
	fmt.println()
}

// value = m / 10^s, rounded to 500 significant digits, half to even
round500 :: proc(m: ^Big, s: ^int) {
	if m.len <= 500 {
		return
	}
	k := m.len - 500
	c := 0
	if m.d[k - 1] != 5 {
		c = 1 if m.d[k - 1] > 5 else -1
	} else {
		for i in 0 ..< k - 1 {
			if m.d[i] != 0 {
				c = 1
			}
		}
	}
	big_shr(m, k)
	s^ -= k
	if c > 0 || (c == 0 && (m.d[0] & 1) == 1) {
		one := big_of(1)
		big_add(m, &one)
		if m.len > 500 {
			big_shr(m, 1)
			s^ -= 1
		}
	}
}

// the balance after the given years as 16-decimal text
balance :: proc(years: int) -> string {
	digits: [600]u8
	n := 0
	for ch in transmute([]u8)string(E) {
		if ch != '.' {
			digits[n] = ch
			n += 1
		}
	}
	s := n - 1
	neg := false
	m := big_from_str(string(digits[:n]))
	p := big_pow10(s)
	big_sub(&m, &p)
	round500(&m, &s)
	for year in 1 ..= years {
		big_mul_small(&m, year)
		round500(&m, &s)
		p = big_pow10(s)
		if !neg {
			if big_cmp(&m, &p) >= 0 {
				big_sub(&m, &p)
			} else {
				big_sub(&p, &m)
				m = p
				neg = true
			}
		} else {
			big_add(&m, &p)
		}
		round500(&m, &s)
	}
	// 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
	round_up := s - 17 < m.len && m.d[s - 17] >= 5
	big_shr(&m, s - 16)
	if round_up {
		one := big_of(1)
		big_add(&m, &one)
	}
	sb: strings.Builder
	strings.builder_init(&sb)
	if neg && m.len > 0 {
		strings.write_byte(&sb, '-')
	}
	total := max(m.len, 17)
	for i := total - 1; i >= 0; i -= 1 {
		strings.write_byte(&sb, u8('0') + (m.d[i] if i < m.len else 0))
		if i == 16 {
			strings.write_byte(&sb, '.')
		}
	}
	return strings.to_string(sb)
}

chaotic_bank_society :: proc() {
	fmt.printfln("Bank balance after 25 years =  %s", balance(25))
	fmt.println()
	for year := 200; year <= 255; year += 5 {
		fmt.printfln("%d -> %s", year, balance(year))
	}
	fmt.println()
}

siegfried_rump :: proc() {
	// 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
	// pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
	a := 77617
	b := 33096
	pos := big_of(1335 * (b / 4))
	for _ in 0 ..< 5 {
		big_mul_small(&pos, b)
	}
	t := big_of(11 * (b / 2))
	for _ in 0 ..< 7 {
		big_mul_small(&t, b)
	}
	big_add(&pos, &t)
	t = big_of(11)
	for _ in 0 ..< 4 {
		big_mul_small(&t, a)
	}
	for _ in 0 ..< 2 {
		big_mul_small(&t, b)
	}
	big_add(&pos, &t)
	neg := big_of(1) // b^6
	for _ in 0 ..< 6 {
		big_mul_small(&neg, b)
	}
	t = big_of(121)
	for _ in 0 ..< 4 {
		big_mul_small(&t, b)
	}
	big_add(&neg, &t)
	t = big_of(2)
	big_add(&neg, &t)
	big_mul_small(&neg, a)
	big_mul_small(&neg, a)
	// r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
	big_sub(&neg, &pos)
	big_mul_small(&neg, 2 * b)
	av := big_of(a)
	den := big_of(2 * b)
	if big_cmp(&neg, &av) >= 0 {
		big_sub(&neg, &av)
		fmt.printfln("rump(77617, 33096) =  -%s", div16(&neg, &den))
	} else {
		big_sub(&av, &neg)
		fmt.printfln("rump(77617, 33096) =  %s", div16(&av, &den))
	}
}

main :: proc() {
	pathological_series()
	chaotic_bank_society()
	siegfried_rump()
}
