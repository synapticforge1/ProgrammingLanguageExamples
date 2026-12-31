// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (it uses the sine of each pair too, and 50 bins from min to max). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: rand.normal and rand.normal_pair in the standard rand module.
module main

import math

struct Minstd {
mut:
	state u64 = 1
}

// f64 returns the next uniform value; it is never 0.
fn (mut rng Minstd) f64() f64 {
	rng.state = rng.state * 48271 % 2147483647
	return f64(rng.state) / 2147483647.0
}

// normal_pair returns two standard normal values (Box-Muller).
fn normal_pair(mut rng Minstd) (f64, f64) {
	u1 := rng.f64()
	u2 := rng.f64()
	r := math.sqrt(-2.0 * math.log(u1))
	angle := 2.0 * math.pi * u2
	return r * math.cos(angle), r * math.sin(angle)
}

fn main() {
	mut rng := Minstd{}
	n := 100000
	mut samples := []f64{cap: n}
	mut sum := 0.0
	for _ in 0 .. n / 2 {
		a, b := normal_pair(mut rng)
		for z in [a, b] {
			x := 50.0 + 4.0 * z
			samples << x
			sum += x
		}
	}
	mean := sum / f64(n)
	mut sq := 0.0
	mut min := samples[0]
	mut max := samples[0]
	for x in samples {
		sq += (x - mean) * (x - mean)
		min = math.min(min, x)
		max = math.max(max, x)
	}
	std := math.sqrt(sq / f64(n))
	println('Sample mean = ${mean:.9f}; Stddev = ${std:.9f}; max = ${max:.9f}; min = ${min:.9f} for ${n} values')
	// Histogram from min to max.
	nbins := 50
	bin_w := (max - min) / f64(nbins)
	mut bins := []int{len: nbins}
	for x in samples {
		mut idx := int((x - min) / bin_w)
		if idx >= nbins { // the largest value lies on the last edge
			idx = nbins - 1
		}
		bins[idx]++
	}
	println('Histogram data:')
	for i, c in bins {
		lo := min + f64(i) * bin_w
		println('Bin ${i + 1}: [${lo:.2f}, ${lo + bin_w:.2f}] Count: ${c}')
	}
}
