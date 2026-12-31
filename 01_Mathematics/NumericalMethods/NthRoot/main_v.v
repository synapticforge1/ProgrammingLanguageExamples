// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (the Rosetta Code V solution only calls math.cbrt, not the root algorithm the task asks for). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import math

fn nth_root(precision int, n int, x f64) f64 {
	mut a := x / n
	mut b := 0.0
	threshold := 1 / math.pow(10, precision)
	for {
		// Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
		b = (1.0 / n) * ((n - 1) * a + x / math.pow(a, n - 1))
		if math.abs(a - b) < threshold {
			break
		}
		a = b
	}
	return b
}

// the exact value of x (1 <= x < 2^53) rounded to the given number of decimals, a tie going to the even digit
// Note (V 0.5.3): "${x:.30f}" fills up with zeros after the shortest form of a double, so the digits are worked out with 64-bit integers.
fn fixed(x f64, places int) string {
	one := u64(1) << 52 // the fraction of such a double is a whole number of 1/2^52
	mut whole := u64(x)
	mut frac := u64((x - f64(whole)) * f64(one))
	mut digits := []u64{}
	for _ in 0 .. places {
		frac *= 10
		digits << frac / one
		frac %= one
	}
	last := if places > 0 { digits.last() } else { whole }
	if frac > one / 2 || (frac == one / 2 && last % 2 == 1) {
		mut i := places - 1
		for i >= 0 && digits[i] == 9 {
			digits[i] = 0
			i--
		}
		if i >= 0 {
			digits[i]++
		} else {
			whole++
		}
	}
	return if places > 0 { '${whole}.' + digits.map(it.str()).join('') } else { whole.str() }
}

fn root_name(n int) string {
	return match n {
		1 { 'identity' }
		2 { 'square root' }
		3 { 'cube root' }
		else { '${n}th root' }
	}
}

fn print_nth_root_table(header string, inputs [][]int) {
	println(header)
	println('-'.repeat(50))
	for t in inputs {
		precision, n, x := t[0], t[1], t[2]
		desc := '${root_name(n)} of ${x} at precision ${precision}'
		println('${desc:-40} -> ' + fixed(nth_root(precision, n, x), precision))
	}
}

fn main() {
	print_nth_root_table('Nth Root:', [[10, 5, 34], [20, 10, 42], [30, 2, 5]])
}
