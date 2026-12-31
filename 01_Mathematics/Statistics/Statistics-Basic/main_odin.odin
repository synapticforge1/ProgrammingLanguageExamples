// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
package main

import "core:fmt"
import "core:math"
import "core:slice"
import "core:strings"

state: i64 = 1

next_number :: proc() -> f64 {
	state = state * 48271 % 2147483647
	return f64(state) / 2147483647
}

sd1 :: proc(numbers: []f64) -> (sd, mean: f64) {
	if len(numbers) == 0 {
		return 0, 0
	}
	for n in numbers {
		mean += n
	}
	mean /= f64(len(numbers))
	for n in numbers {
		sd += (n - mean) * (n - mean)
	}
	sd = math.sqrt(sd / f64(len(numbers)))
	return
}

sd2 :: proc(numbers: []f64) -> (sd, mean: f64) {
	if len(numbers) == 0 {
		return 0, 0
	}
	sx, sxx, n: f64
	for x in numbers {
		sx += x
		sxx += x * x
		n += 1
	}
	return math.sqrt(n * sxx - sx * sx) / n, sx / n
}

histogram :: proc(numbers: []f64) {
	h: [10]int
	maxwidth :: 50 // characters
	for n in numbers {
		h[int(n * 10)] += 1
	}
	mx := slice.max(h[:])
	fmt.println()
	for i, n in h {
		bar := strings.repeat("+", i * maxwidth / mx, context.temp_allocator)
		fmt.printfln("%.1f: %s", f64(n) / 10, bar)
	}
	fmt.println()
}

main :: proc() {
	size := 10
	for _ in 1 ..= 5 {
		n := make([]f64, size)
		defer delete(n)
		for &x in n {
			x = next_number()
		}
		fmt.printfln("\n##\n## %d numbers\n##", size)
		sd, mean := sd1(n)
		fmt.printfln("  Naive  method: sd: %.6f, mean: %.6f", sd, mean)
		sd, mean = sd2(n)
		fmt.printfln("  Second method: sd: %.6f, mean: %.6f", sd, mean)
		histogram(n)
		size *= 10
	}
}
