// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
package main

import "core:fmt"
import "core:math"
import "core:time"

END :: 10.0

Slope :: proc(t, y: f64) -> f64

slope :: proc(t, y: f64) -> f64 {
	return t * math.sqrt(y)
}

// The textbook form: works for any slope function and keeps every point.
general :: proc(f: Slope, steps: int) -> f64 {
	h := END / f64(steps)
	ys := make([]f64, steps + 1)
	defer delete(ys)
	ys[0] = 1
	for i in 0 ..< steps {
		t, y := f64(i) * h, ys[i]
		k1 := h * f(t, y)
		k2 := h * f(t + h / 2, y + k1 / 2)
		k3 := h * f(t + h / 2, y + k2 / 2)
		k4 := h * f(t + h, y + k3)
		ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6
	}
	return ys[steps]
}

// The same method with the slope written into the loop, and only the last point kept.
written_out :: proc(start: f64, steps: int) -> f64 {
	y := start
	h := END / f64(steps)
	half, sixth := h / 2, h / 6
	for i in 0 ..< steps {
		t := f64(i) * h
		mid := t + half
		a := t * math.sqrt(y)
		b := mid * math.sqrt(y + half * a)
		c := mid * math.sqrt(y + half * b)
		d := (t + h) * math.sqrt(y + h * c)
		y += sixth * (a + 2 * (b + c) + d)
	}
	return y
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
extrapolation :: proc(f: Slope, steps: int) -> f64 {
	h := END / f64(steps)
	y := 1.0
	table: [7]f64
	for i in 0 ..< steps {
		t := f64(i) * h
		first := f(t, y)
		for k in 0 ..< len(table) {
			parts := 2 * (k + 1)
			part := h / f64(parts)
			before, now := y, y + part * first
			for s in 1 ..< parts {
				before, now = now, before + 2 * part * f(t + f64(s) * part, now)
			}
			table[k] = (before + now + part * f(t + h, now)) / 2
			#reverse for &entry, j in table[:k] {
				ratio := f64(parts) / f64(2 * (j + 1))
				entry = table[j + 1] + (table[j + 1] - entry) / (ratio * ratio - 1)
			}
		}
		y = table[0]
	}
	return y
}

// Finishes one start value before it begins the next.
one_by_one :: proc(ys: []f64, steps: int) {
	for &y in ys {
		y = written_out(y, steps)
	}
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
side_by_side :: proc(ys: []f64, steps: int) {
	h := END / f64(steps)
	half, sixth := h / 2, h / 6
	for step in 0 ..< steps {
		t := f64(step) * h
		mid, end := t + half, t + h
		for &y in ys {
			a := t * math.sqrt(y)
			b := mid * math.sqrt(y + half * a)
			c := mid * math.sqrt(y + half * b)
			d := end * math.sqrt(y + h * c)
			y += sixth * (a + 2 * (b + c) + d)
		}
	}
}

report_one :: proc(name: string, steps: int, solve: proc(steps: int) -> f64) {
	start := time.tick_now()
	y := solve(steps)
	ms := time.duration_milliseconds(time.tick_since(start))
	// Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
	units := int((y - 676) * (1 << 43))
	fmt.printfln("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place", name, steps, y, units)
	fmt.eprintfln("One start value, %s, %d steps: %.3f ms", name, steps, ms)
}

report_many :: proc(name: string, steps: int, solve: proc(ys: []f64, steps: int)) {
	ys: [1000]f64
	for &y, i in ys {
		y = 1 + f64(i) / 100
	}
	start := time.tick_now()
	solve(ys[:], steps)
	ms := time.duration_milliseconds(time.tick_since(start))
	total := 0.0
	for y in ys {
		total += y
	}
	fmt.printfln("%d start values, %s, %d steps: sum of y(10) = %.6f", len(ys), name, steps, total)
	fmt.eprintfln("%d start values, %s, %d steps: %.3f ms", len(ys), name, steps, ms)
}

main :: proc() {
	report_one("general", 1000000, proc(steps: int) -> f64 {return general(slope, steps)})
	report_one("written out", 1000000, proc(steps: int) -> f64 {return written_out(1, steps)})
	report_one("extrapolation", 10, proc(steps: int) -> f64 {return extrapolation(slope, steps)})
	report_many("one by one", 1000, one_by_one)
	report_many("side by side", 1000, side_by_side)
}
