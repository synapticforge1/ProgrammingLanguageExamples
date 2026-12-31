// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Transliterated from main_c.c (the Rosetta Code V solution is the V stack language, not V (Vlang)). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn ackermann(m int, n int) int {
	if m == 0 {
		return n + 1
	}
	if n == 0 {
		return ackermann(m - 1, 1)
	}
	return ackermann(m - 1, ackermann(m, n - 1))
}

fn main() {
	for m in 0 .. 5 {
		for n in 0 .. 5 - m {
			println('A(${m}, ${n}) = ${ackermann(m, n)}')
		}
	}
}
