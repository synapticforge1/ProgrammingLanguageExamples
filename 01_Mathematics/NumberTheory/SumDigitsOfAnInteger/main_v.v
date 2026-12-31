// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const digits = [[1, 10], [12345, 10], [-123045, 10], [0xfe, 16], [0xf0e, 16]]

fn main() {
	for val in digits {println(sum_digits(val[0], val[1]))}
}

fn sum_digits(num int, base int) int {
	// the sign is dropped first, as main_py.py does with abs()
	mut sum, mut temp := 0, if num < 0 { -num } else { num }
	for temp > 0 {
		sum += temp % base
		temp /= base
	}
	return sum
}
