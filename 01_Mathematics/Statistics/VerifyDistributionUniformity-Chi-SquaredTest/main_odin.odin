// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

Ifctn :: proc(t: f64) -> f64

// Numerical integration method
simpson3_8 :: proc(f: Ifctn, a, b: f64, n: int) -> f64 {
	h := (b - a) / f64(n)
	h1 := h / 3.0
	sum := f(a) + f(b)

	for j := 3 * n - 1; j > 0; j -= 1 {
		l1 := 3.0 if j % 3 != 0 else 2.0
		sum += l1 * f(a + h1 * f64(j))
	}
	return h * sum / 8.0
}

A :: 12
coefs: [A]f64
coefs_ready := false

gamma_spouge :: proc(z: f64) -> f64 {
	if !coefs_ready {
		k1_factrl := 1.0
		coefs[0] = math.sqrt(f64(2.0 * math.PI))
		for i in 1 ..< A {
			k := f64(i)
			coefs[i] = math.exp(A - k) * math.pow(A - k, k - 0.5) / k1_factrl
			k1_factrl *= -k
		}
		coefs_ready = true
	}

	accum := coefs[0]
	for i in 1 ..< A {
		accum += coefs[i] / (z + f64(i))
	}
	accum *= math.exp(-(z + A)) * math.pow(z + A, z + 0.5)
	return accum / z
}

aa1: f64
f0 :: proc(t: f64) -> f64 {
	return math.pow(t, aa1) * math.exp(-t)
}

gamma_incomplete_q :: proc(a, x: f64) -> f64 {
	h := 1.5e-2 // approximate integration step size

	// this cuts off the tail of the integration to speed things up
	aa1 = a - 1
	y := aa1
	for f0(y) * (x - y) > 2.0e-8 && y < x {y += 0.4}
	if y > x {y = x}

	return 1.0 - simpson3_8(f0, 0, y, int(y / h)) / gamma_spouge(a)
}

chi2_uniform_distance :: proc(ds: []int) -> f64 {
	expected, sum: f64
	for d in ds {expected += f64(d)}
	expected /= f64(len(ds))

	for d in ds {
		x := f64(d) - expected
		sum += x * x
	}
	return sum / expected
}

chi2_probability :: proc(dof: int, distance: f64) -> f64 {
	return gamma_incomplete_q(0.5 * f64(dof), 0.5 * distance)
}

chi_is_uniform :: proc(dset: []int, significance: f64) -> bool {
	dof := len(dset) - 1
	dist := chi2_uniform_distance(dset)
	return chi2_probability(dof, dist) > significance
}

main :: proc() {
	dsets := [][]int{
		{199809, 200665, 199607, 200270, 199649},
		{522573, 244456, 139979, 71531, 21461},
	}

	for ds in dsets {
		fmt.println("Data set:", ds)
		dist := chi2_uniform_distance(ds)
		dof := len(ds) - 1
		fmt.printf("dof: %d distance: %.4f\n", dof, dist)
		prob := chi2_probability(dof, dist)
		fmt.printf("probability: %.4f\n", prob)
		fmt.printf("uniform?  %s\n", "Yes" if chi_is_uniform(ds, 0.05) else "No")
	}
}
