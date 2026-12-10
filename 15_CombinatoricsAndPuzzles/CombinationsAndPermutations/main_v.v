// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math

fn perm(n f64, k f64) f64 {
	mut result := 1.0
	mut i := 0.0
	for i < k {
		result *= n - i
		i += 1.0
	}
	return result
}

fn comb(n f64, k f64) f64 {
	return perm(n, k) / perm(k, k)
}

fn main() {
	p := 12.0
	c := 60.0
	mut j := 1.0
	mut k := 10.0
	for j < p {
		println('P(${p:.1f},${j:.1f}) = ${i64(math.floor(perm(p, j)))}')
		j += 1.0
	}
	for k < c {
		println('C(${c:.1f},${k:.1f}) = ${i64(math.floor(comb(c, k)))}')
		k += 10.0
	}
}
