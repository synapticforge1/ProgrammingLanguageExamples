// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:math/cmplx"

// allocates with the temporary allocator, freed once at the end of main
fft :: proc(x: []complex128) -> []complex128 {
	N := len(x)
	if N <= 1 {return x}
	evens := make([]complex128, N / 2, context.temp_allocator)
	odds := make([]complex128, N / 2, context.temp_allocator)
	for i in 0 ..< N / 2 {
		evens[i] = x[2 * i]
		odds[i] = x[2 * i + 1]
	}
	even := fft(evens)
	odd := fft(odds)
	result := make([]complex128, N, context.temp_allocator)
	for k in 0 ..< N / 2 {
		t := cmplx.exp(complex(0, -2 * math.PI * f64(k) / f64(N))) * odd[k]
		result[k] = even[k] + t
		result[k + N / 2] = even[k] - t
	}
	return result
}

main :: proc() {
	defer free_all(context.temp_allocator)
	x := []complex128{1, 1, 1, 1, 0, 0, 0, 0}
	for f, i in fft(x) {
		if i > 0 {fmt.print(" ")}
		fmt.printf("%.3f", abs(f))
	}
	fmt.println()
}
