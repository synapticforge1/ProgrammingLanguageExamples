// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_cpp.cpp (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).

// unsigned big integer: decimal digits, least significant first, no leading zeros (empty is zero)
struct Big {
mut:
	d []int
}

fn big_of(v0 int) Big {
	mut a := Big{}
	mut v := v0
	for v > 0 {
		a.d << v % 10
		v /= 10
	}
	return a
}

fn big_from_str(s string) Big {
	mut a := Big{}
	for i := s.len - 1; i >= 0; i-- {
		a.d << int(s[i]) - 48
	}
	a.trim()
	return a
}

fn big_pow10(s int) Big {
	mut a := Big{
		d: []int{len: s + 1, init: 0}
	}
	a.d[s] = 1
	return a
}

fn (a Big) copy() Big {
	return Big{
		d: a.d.clone()
	}
}

fn (mut a Big) trim() {
	for a.d.len > 0 && a.d[a.d.len - 1] == 0 {
		a.d.delete_last()
	}
}

fn (a Big) len() int {
	return a.d.len
}

fn (mut a Big) mul_small(k int) {
	mut carry := 0
	for i in 0 .. a.d.len {
		v := a.d[i] * k + carry
		a.d[i] = v % 10
		carry = v / 10
	}
	for carry > 0 {
		a.d << carry % 10
		carry /= 10
	}
}

fn (a Big) cmp(b Big) int {
	if a.len() != b.len() {
		return if a.len() < b.len() { -1 } else { 1 }
	}
	for i := a.len() - 1; i >= 0; i-- {
		if a.d[i] != b.d[i] {
			return if a.d[i] < b.d[i] { -1 } else { 1 }
		}
	}
	return 0
}

fn (mut a Big) add(b Big) {
	n := if a.d.len > b.d.len { a.d.len } else { b.d.len }
	mut carry := 0
	for i in 0 .. n {
		v := (if i < a.d.len { a.d[i] } else { 0 }) + (if i < b.d.len { b.d[i] } else { 0 }) + carry
		if i < a.d.len {
			a.d[i] = v % 10
		} else {
			a.d << v % 10
		}
		carry = v / 10
	}
	if carry > 0 {
		a.d << carry
	}
}

// a -= b, requires a >= b
fn (mut a Big) sub(b Big) {
	mut borrow := 0
	for i in 0 .. a.d.len {
		v := a.d[i] - (if i < b.d.len { b.d[i] } else { 0 }) - borrow
		borrow = if v < 0 { 1 } else { 0 }
		a.d[i] = if v < 0 { v + 10 } else { v }
	}
	a.trim()
}

// drops the k lowest digits
fn (mut a Big) shr(k int) {
	if k >= a.d.len {
		a.d = []int{}
	} else {
		a.d = a.d[k..].clone()
	}
}

// num / den with 16 decimals, half up (num, den > 0)
fn div16(num Big, den Big) string {
	mut r := num.copy()
	mut q0 := 0
	for r.cmp(den) >= 0 {
		r.sub(den)
		q0++
	}
	mut f := []int{len: 17, init: 0}
	for i in 0 .. 17 {
		r.mul_small(10)
		mut d := 0
		for r.cmp(den) >= 0 {
			r.sub(den)
			d++
		}
		f[i] = d
	}
	if f[16] >= 5 {
		mut i := 15
		for i >= 0 && f[i] == 9 {
			f[i] = 0
			i--
		}
		if i >= 0 {
			f[i]++
		} else {
			q0++
		}
	}
	mut out := '${q0}.'
	for i in 0 .. 16 {
		out += f[i].str()
	}
	return out
}

fn pathological_series() {
	// v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
	// (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
	mut m := []Big{len: 101, init: Big{}}
	m[2] = big_of(8)
	m[3] = big_of(148)
	m[4] = big_of(1388)
	for k in 4 .. 100 {
		mut t := m[k - 2].copy()
		t.mul_small(3000)
		mut next := m[k].copy()
		next.mul_small(111)
		next.add(t)
		t = m[k - 1].copy()
		t.mul_small(1130)
		next.sub(t)
		m[k + 1] = next
	}
	for n in [3, 4, 5, 6, 7, 8, 20, 30, 50, 100] {
		println('${n:4} -> ${div16(m[n], m[n - 1])}')
	}
	println('')
}

const e = '2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351'

// value = m / 10^s, rounded to 500 significant digits, half to even
fn round500(mut m Big, mut s []int) {
	if m.len() <= 500 {
		return
	}
	k := m.len() - 500
	mut c := 0
	if m.d[k - 1] != 5 {
		c = if m.d[k - 1] > 5 { 1 } else { -1 }
	} else {
		for i in 0 .. k - 1 {
			if m.d[i] != 0 {
				c = 1
			}
		}
	}
	m.shr(k)
	s[0] -= k
	if c > 0 || (c == 0 && m.d[0] % 2 == 1) {
		m.add(big_of(1))
		if m.len() > 500 {
			m.shr(1)
			s[0] -= 1
		}
	}
}

// the balance after the given years as 16-decimal text
fn balance(years int) string {
	digits := e.replace('.', '')
	mut s := [digits.len - 1]
	mut neg := false
	mut m := big_from_str(digits)
	m.sub(big_pow10(s[0]))
	round500(mut m, mut s)
	for year in 1 .. years + 1 {
		m.mul_small(year)
		round500(mut m, mut s)
		mut p := big_pow10(s[0])
		if !neg {
			if m.cmp(p) >= 0 {
				m.sub(p)
			} else {
				p.sub(m)
				m = p.copy()
				neg = true
			}
		} else {
			m.add(p)
		}
		round500(mut m, mut s)
	}
	// 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
	round_up := s[0] - 17 < m.len() && m.d[s[0] - 17] >= 5
	m.shr(s[0] - 16)
	if round_up {
		m.add(big_of(1))
	}
	mut out := ''
	if neg && m.len() > 0 {
		out += '-'
	}
	total := if m.len() > 17 { m.len() } else { 17 }
	for i := total - 1; i >= 0; i-- {
		out += (if i < m.len() { m.d[i] } else { 0 }).str()
		if i == 16 {
			out += '.'
		}
	}
	return out
}

fn chaotic_bank_society() {
	println('Bank balance after 25 years =  ${balance(25)}')
	println('')
	for year := 200; year <= 255; year += 5 {
		println('${year} -> ${balance(year)}')
	}
	println('')
}

fn siegfried_rump() {
	// 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
	// pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
	a := 77617
	b := 33096
	mut pos := big_of(1335 * (b / 4))
	for _ in 0 .. 5 {
		pos.mul_small(b)
	}
	mut t := big_of(11 * (b / 2))
	for _ in 0 .. 7 {
		t.mul_small(b)
	}
	pos.add(t)
	t = big_of(11)
	for _ in 0 .. 4 {
		t.mul_small(a)
	}
	for _ in 0 .. 2 {
		t.mul_small(b)
	}
	pos.add(t)
	mut neg := big_of(1) // b^6
	for _ in 0 .. 6 {
		neg.mul_small(b)
	}
	t = big_of(121)
	for _ in 0 .. 4 {
		t.mul_small(b)
	}
	neg.add(t)
	neg.add(big_of(2))
	neg.mul_small(a)
	neg.mul_small(a)
	// r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
	neg.sub(pos)
	neg.mul_small(2 * b)
	mut av := big_of(a)
	den := big_of(2 * b)
	if neg.cmp(av) >= 0 {
		neg.sub(av)
		println('rump(77617, 33096) =  -${div16(neg, den)}')
	} else {
		av.sub(neg)
		println('rump(77617, 33096) =  ${div16(av, den)}')
	}
}

fn main() {
	pathological_series()
	chaotic_bank_society()
	siegfried_rump()
}
