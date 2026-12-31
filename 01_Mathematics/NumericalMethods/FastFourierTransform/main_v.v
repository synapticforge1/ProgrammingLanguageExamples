// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The output is the magnitude of each value, like main_py.py.
import math.complex { Complex, complex }
import math { cos, sin }

fn ditfft2(x []f64, mut y []Complex, n int, s int) {
	if n == 1 {
		y[0] = complex(x[0], 0)
		return
	}
	ditfft2(x, mut y, n / 2, 2 * s)
	ditfft2(x[s..], mut y[n / 2..], n / 2, 2 * s)
	for k := 0; k < n / 2; k++ {
		theta := -2 * math.pi * f64(k) / f64(n)
		tf := complex(cos(theta), sin(theta)) * y[k + n / 2]
		y[k], y[k + n / 2] = y[k] + tf, y[k] - tf
	}
}

fn main() {
	x := [f64(1), 1, 1, 1, 0, 0, 0, 0]
	mut y := []Complex{len: x.len}
	ditfft2(x, mut y, x.len, 1)
	println(y.map('${it.abs():.3f}').join(' '))
}
