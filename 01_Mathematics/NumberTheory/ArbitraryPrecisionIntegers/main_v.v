// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
import math.big
import math

fn main() {
	mut x := u32(math.pow(3, 2))
	x = u32(math.pow(4, x))
	mut y := big.integer_from_int(5)
	y = y.pow(x)
	str := y.str()
	println('5**4**3**2 = ${str[..20]}...${str[str.len - 20..]} and has ${str.len} digits')
}
