// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Mutual recursion (Rosetta Code): Hofstadter's Female and Male
// sequences, defined by two genuinely mutually recursive
// functions:
//   F(0) = 1,  M(0) = 0
//   F(n) = n - M(F(n-1)),  M(n) = n - F(M(n-1))   for n > 0
// The naive recursion is exponential, so the mutually recursive
// methods consult (and fill) shared memo tables held in a small
// state struct; the recursion structure itself is unchanged.
struct Hofstadter {
mut:
	f_memo []int
	m_memo []int
}

fn (mut h Hofstadter) female(n int) int {
	if h.f_memo[n] >= 0 {
		return h.f_memo[n]
	}
	v := if n == 0 { 1 } else { n - h.male(h.female(n - 1)) }
	h.f_memo[n] = v
	return v
}

fn (mut h Hofstadter) male(n int) int {
	if h.m_memo[n] >= 0 {
		return h.m_memo[n]
	}
	v := if n == 0 { 0 } else { n - h.female(h.male(n - 1)) }
	h.m_memo[n] = v
	return v
}

fn join(a []int) string {
	mut parts := []string{}
	for v in a {
		parts << v.str()
	}
	return '[' + parts.join(', ') + ']'
}

fn main() {
	mut h := Hofstadter{
		f_memo: []int{len: 201, init: -1}
		m_memo: []int{len: 201, init: -1}
	}
	mut fs, mut ms := []int{}, []int{}
	for i in 0 .. 20 {
		fs << h.female(i)
		ms << h.male(i)
	}
	println(join(fs))
	println(join(ms))
	// Known terms (OEIS A005378 / A005379).
	assert fs == [1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 11, 11, 12]
	assert ms == [0, 0, 1, 2, 2, 3, 4, 4, 5, 6, 6, 7, 7, 8, 9, 9, 10, 11, 11, 12]
	// Defining identities hold at larger n as well.
	h.female(200)
	h.male(200)
	for n in 1 .. 201 {
		assert h.f_memo[n] == n - h.male(h.female(n - 1))
		assert h.m_memo[n] == n - h.female(h.male(n - 1))
	}
}
