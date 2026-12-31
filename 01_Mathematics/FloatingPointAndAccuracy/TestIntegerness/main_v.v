// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import math
import math.complex as cmplx

fn is_integer(f f64) bool {
	return math.is_finite(f) && f == math.floor(f)
}

fn is_integer_complex(z cmplx.Complex) bool {
	return is_integer(z.re) && z.im == 0.0
}

fn py(b bool) string {
	return if b { 'True' } else { 'False' }
}

fn main() {
	list := [cmplx.complex(1.0, 0), cmplx.complex(2, 0), cmplx.complex(3.0, 0.0), cmplx.complex(4.1, 0),
		cmplx.complex(3, 4), cmplx.complex(5.6, 0)]
	println('[' + list.map(py(is_integer_complex(it))).join(', ') + ']')

	println(py(is_integer(25.000000)))
	println(py(is_integer(24.999999)))
	println(py(is_integer(25.000100)))
	println(py(is_integer(-2.1e120)))
	println(py(is_integer(-5e-2)))
	println(py(is_integer(math.nan())))
	println(py(is_integer(math.inf(1))))
	println(py(is_integer_complex(cmplx.complex(5.0, 0.0))))
	println(py(is_integer_complex(cmplx.complex(5, -5))))
}
