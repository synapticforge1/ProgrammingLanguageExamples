// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's isqrt, triples and the extra-credit loop are kept; only the printing follows main_py.py.
import math

fn isqrt(n i64) i64 {
	mut r := i64(math.sqrt(f64(n)))
	for (r + 1) * (r + 1) <= n {
		r++
	}
	for r * r > n {
		r--
	}
	return r
}

fn triples(max_side i64, kind int) [][]i64 {
	mut out := [][]i64{}
	for a := i64(1); a <= max_side; a++ {
		for b := a; b <= max_side; b++ {
			s := match kind {
				90 { a * a + b * b }
				60 { a * a + b * b - a * b }
				120 { a * a + b * b + a * b }
				else { i64(0) }
			}
			c := isqrt(s)
			if c * c == s && c >= 1 && c <= max_side {
				mut t := [a, b, c]
				t.sort()
				out << t.clone()
			}
		}
	}
	out.sort_with_compare(fn (x &[]i64, y &[]i64) int {
		for i in 0 .. 3 {
			if (*x)[i] != (*y)[i] {
				return int((*x)[i] - (*y)[i])
			}
		}
		return 0
	})
	// deduplicate (same unordered triple found from different sides)
	mut dedup := [][]i64{}
	for t in out {
		if dedup.len == 0 || dedup[dedup.len - 1] != t {
			dedup << t.clone()
		}
	}
	return dedup
}

fn main() {
	println('Integer triangular triples for sides 1..13:')
	for kind in [90, 60, 120] {
		ts := triples(13, kind)
		pad := if kind < 100 { ' ' } else { '' }
		println('  ${pad}${kind} degrees has ${ts.len} solutions:')
		mut parts := []string{}
		for t in ts {
			parts << '(${t[0]}, ${t[1]}, ${t[2]})'
		}
		println('    [${parts.join(', ')}]')
	}
	mut count := i64(0)
	for a := i64(1); a <= 10000; a++ {
		for b := a; b <= 10000; b++ {
			s := a * a + b * b - a * b
			c := isqrt(s)
			if c * c == s && !(a == b && b == c) {
				count++
			}
		}
	}
	println('Extra credit: ${count}')
}
