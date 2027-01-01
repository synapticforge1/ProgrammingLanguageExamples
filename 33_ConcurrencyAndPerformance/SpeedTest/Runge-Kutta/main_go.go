// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
// Note: on ARM, Go may compute a * b + c with one rounding instead of two; float64(a * b) prevents that, so the results are the
// same everywhere.
package main

import (
	"fmt"
	"math"
	"os"
	"time"
)

const end = 10.0

func slope(t, y float64) float64 {
	return t * math.Sqrt(y)
}

// The textbook form: works for any slope function and keeps every point.
func general(f func(t, y float64) float64, steps int) float64 {
	h := end / float64(steps)
	ys := make([]float64, steps+1)
	ys[0] = 1
	for i := range steps {
		t, y := float64(float64(i)*h), ys[i]
		k1 := float64(h * f(t, y))
		k2 := float64(h * f(t+h/2, y+k1/2))
		k3 := float64(h * f(t+h/2, y+k2/2))
		k4 := float64(h * f(t+h, y+k3))
		ys[i+1] = y + (k1+float64(2*k2)+float64(2*k3)+k4)/6
	}
	return ys[steps]
}

// The same method with the slope written into the loop, and only the last point kept.
func writtenOut(y float64, steps int) float64 {
	h := end / float64(steps)
	half, sixth := h/2, h/6
	for i := range steps {
		t := float64(float64(i) * h)
		mid := t + half
		a := float64(t * math.Sqrt(y))
		b := float64(mid * math.Sqrt(y+float64(half*a)))
		c := float64(mid * math.Sqrt(y+float64(half*b)))
		d := float64((t + h) * math.Sqrt(y+float64(h*c)))
		y += float64(sixth * (a + float64(2*(b+c)) + d))
	}
	return y
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
func extrapolation(f func(t, y float64) float64, steps int) float64 {
	h := end / float64(steps)
	y := 1.0
	var table [7]float64
	for i := range steps {
		t := float64(float64(i) * h)
		first := f(t, y)
		for k := range table {
			parts := 2 * (k + 1)
			part := h / float64(parts)
			before, now := y, y+float64(part*first)
			for s := 1; s < parts; s++ {
				before, now = now, before+float64(2*part*f(t+float64(float64(s)*part), now))
			}
			table[k] = (before + now + float64(part*f(t+h, now))) / 2
			for j := k - 1; j >= 0; j-- {
				ratio := float64(parts) / float64(2*(j+1))
				table[j] = table[j+1] + (table[j+1]-table[j])/(float64(ratio*ratio)-1)
			}
		}
		y = table[0]
	}
	return y
}

// Finishes one start value before it begins the next.
func oneByOne(ys []float64, steps int) {
	for i, y := range ys {
		ys[i] = writtenOut(y, steps)
	}
}

// Takes every start value one step further, then does the next step. Go uses no vector instructions here, but the values do not
// depend on each other, so the processor works on several at once.
func sideBySide(ys []float64, steps int) {
	h := end / float64(steps)
	half, sixth := h/2, h/6
	for step := range steps {
		t := float64(float64(step) * h)
		mid, last := t+half, t+h
		for i, y := range ys {
			a := float64(t * math.Sqrt(y))
			b := float64(mid * math.Sqrt(y+float64(half*a)))
			c := float64(mid * math.Sqrt(y+float64(half*b)))
			d := float64(last * math.Sqrt(y+float64(h*c)))
			ys[i] = y + float64(sixth*(a+float64(2*(b+c))+d))
		}
	}
}

func reportOne(name string, steps int, solve func(steps int) float64) {
	start := time.Now()
	y := solve(steps)
	ms := time.Since(start).Seconds() * 1000
	// Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
	units := int((y - 676) * (1 << 43))
	fmt.Printf("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place\n", name, steps, y, units)
	fmt.Fprintf(os.Stderr, "One start value, %s, %d steps: %.3f ms\n", name, steps, ms)
}

func reportMany(name string, steps int, solve func(ys []float64, steps int)) {
	ys := make([]float64, 1000)
	for i := range ys {
		ys[i] = 1 + float64(i)/100
	}
	start := time.Now()
	solve(ys, steps)
	ms := time.Since(start).Seconds() * 1000
	total := 0.0
	for _, y := range ys {
		total += y
	}
	fmt.Printf("%d start values, %s, %d steps: sum of y(10) = %.6f\n", len(ys), name, steps, total)
	fmt.Fprintf(os.Stderr, "%d start values, %s, %d steps: %.3f ms\n", len(ys), name, steps, ms)
}

func main() {
	reportOne("general", 1000000, func(steps int) float64 { return general(slope, steps) })
	reportOne("written out", 1000000, func(steps int) float64 { return writtenOut(1, steps) })
	reportOne("extrapolation", 10, func(steps int) float64 { return extrapolation(slope, steps) })
	reportMany("one by one", 1000, oneByOne)
	reportMany("side by side", 1000, sideBySide)
}
