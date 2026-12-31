// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code V solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Narcissistics {
	max_len int
mut:
	power   []i64
	dsum    []i64
	count   []int
	len     int
	results []i64
}

fn new_narcissistics(max_len int) Narcissistics {
	return Narcissistics{
		max_len: max_len
		power: []i64{len: 10}
		dsum: []i64{len: max_len + 1}
		count: []int{len: 10}
	}
}

fn (mut n Narcissistics) check_perm() {
	mut out := []int{len: 10}
	s := n.dsum[0].str()
	for ch in s {
		c := int(ch) - 48
		out[c]++
		if out[c] > n.count[c] {
			return
		}
	}
	if s.len == n.len {
		n.results << n.dsum[0]
	}
}

fn (mut n Narcissistics) narc2(pos int, start int) {
	if pos == 0 {
		n.check_perm()
		return
	}
	mut d := start
	for {
		n.dsum[pos - 1] = n.dsum[pos] + n.power[d]
		n.count[d]++
		n.narc2(pos - 1, d)
		n.count[d]--
		if d == 0 {
			break
		}
		d--
	}
}

fn (mut n Narcissistics) show(k int) {
	n.len = k
	n.results = []i64{}
	for i in 0 .. 10 {
		mut p := i64(1)
		for _ in 0 .. k {
			p *= i
		}
		n.power[i] = p
	}
	n.dsum[k] = 0
	n.narc2(k, 9)
	n.results.sort()
	mut output := 'length ${k}: '
	for r in n.results {
		output += '${r} '
	}
	println(output)
}

fn main() {
	mut narc := new_narcissistics(8)
	for i in 1 .. narc.max_len + 1 {
		narc.show(i)
	}
}
