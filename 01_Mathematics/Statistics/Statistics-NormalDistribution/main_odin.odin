// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: float64_normal in core:math/rand.
package main

import "core:fmt"
import "core:math"
import "core:slice"

state: u64 = 1

// the next uniform value, never 0
uniform :: proc() -> f64 {
	state = state * 48271 % 2147483647
	return f64(state) / 2147483647
}

normal_values :: proc(mean, stddev: f64, size: int) -> []f64 {
	data := make([]f64, size)
	for i := 0; i < size; i += 2 {
		r := stddev * math.sqrt(-2 * math.ln(uniform()))
		angle := 2 * math.PI * uniform()
		data[i] = mean + r * math.cos(angle)
		if i + 1 < size {data[i + 1] = mean + r * math.sin(angle)}
	}
	return data
}

main :: proc() {
	size := 100000
	data := normal_values(50, 4, size)
	defer delete(data)

	sum, squares: f64
	for x in data {sum += x}
	mn := sum / f64(size)
	for x in data {squares += (x - mn) * (x - mn)}
	sd := math.sqrt(squares / f64(size))
	min_val, max_val, _ := slice.min_max(data)
	fmt.printfln("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values", mn, sd, max_val, min_val, size)

	// Histogram calculation
	bins: [50]int
	bin_width := (max_val - min_val) / len(bins)
	for value in data {
		bins[min(int((value - min_val) / bin_width), len(bins) - 1)] += 1 // the largest value lies on the last edge
	}

	fmt.println("Histogram data:")
	for count, index in bins {
		bin_start := min_val + f64(index) * bin_width
		fmt.printfln("Bin %d: [%.2f, %.2f] Count: %d", index + 1, bin_start, bin_start + bin_width, count)
	}
}
