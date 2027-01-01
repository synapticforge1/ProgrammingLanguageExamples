// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
// Note: `v` builds without optimization unless told to; build a speed test with `v -prod`.
import math
import time

const end = 10.0

fn slope(t f64, y f64) f64 {
	return t * math.sqrt(y)
}

// The textbook form: works for any slope function and keeps every point.
fn general(f fn (f64, f64) f64, steps int) f64 {
	h := end / f64(steps)
	mut ys := []f64{len: steps + 1}
	ys[0] = 1
	for i in 0 .. steps {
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
fn written_out(start f64, steps int) f64 {
	mut y := start
	h := end / f64(steps)
	half, sixth := h / 2, h / 6
	for i in 0 .. steps {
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
fn extrapolation(f fn (f64, f64) f64, steps int) f64 {
	h := end / f64(steps)
	mut y := 1.0
	mut table := [7]f64{}
	for i in 0 .. steps {
		t := f64(i) * h
		first := f(t, y)
		for k in 0 .. 7 {
			parts := 2 * (k + 1)
			part := h / f64(parts)
			mut before, mut now := y, y + part * first
			for s in 1 .. parts {
				before, now = now, before + 2 * part * f(t + f64(s) * part, now)
			}
			table[k] = (before + now + part * f(t + h, now)) / 2
			for j := k - 1; j >= 0; j-- {
				ratio := f64(parts) / f64(2 * (j + 1))
				table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1)
			}
		}
		y = table[0]
	}
	return y
}

// Finishes one start value before it begins the next.
fn one_by_one(mut ys []f64, steps int) {
	for mut y in ys {
		y = written_out(y, steps)
	}
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the C compiler
// turns the inner loop into vector instructions.
// Note (V 0.5.3): that only works without bounds checks and with C's own square root, since V compiles its math module separately.
// `for mut y in ys` calls a function for every value.
@[direct_array_access]
fn side_by_side(mut ys []f64, steps int) {
	h := end / f64(steps)
	half, sixth := h / 2, h / 6
	for step in 0 .. steps {
		t := f64(step) * h
		mid, last := t + half, t + h
		for i in 0 .. ys.len {
			y := ys[i]
			a := t * C.sqrt(y)
			b := mid * C.sqrt(y + half * a)
			c := mid * C.sqrt(y + half * b)
			d := last * C.sqrt(y + h * c)
			ys[i] = y + sixth * (a + 2 * (b + c) + d)
		}
	}
}

fn report_one(name string, steps int, solve fn (int) f64) {
	watch := time.new_stopwatch()
	y := solve(steps)
	ms := f64(watch.elapsed().nanoseconds()) / 1e6
	// Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
	units := int((y - 676) * f64(i64(1) << 43))
	println('One start value, ${name}, ${steps} steps: y(10) = ${y:.6f}, off by ${units} units in the last place')
	eprintln('One start value, ${name}, ${steps} steps: ${ms:.3f} ms')
}

fn report_many(name string, steps int, solve fn (mut []f64, int)) {
	mut ys := []f64{len: 1000, init: 1 + f64(index) / 100}
	watch := time.new_stopwatch()
	solve(mut ys, steps)
	ms := f64(watch.elapsed().nanoseconds()) / 1e6
	mut total := 0.0
	for y in ys {
		total += y
	}
	println('${ys.len} start values, ${name}, ${steps} steps: sum of y(10) = ${total:.6f}')
	eprintln('${ys.len} start values, ${name}, ${steps} steps: ${ms:.3f} ms')
}

fn main() {
	report_one('general', 1000000, fn (steps int) f64 {
		return general(slope, steps)
	})
	report_one('written out', 1000000, fn (steps int) f64 {
		return written_out(1, steps)
	})
	report_one('extrapolation', 10, fn (steps int) f64 {
		return extrapolation(slope, steps)
	})
	report_many('one by one', 1000, one_by_one)
	report_many('side by side', 1000, side_by_side)
}
