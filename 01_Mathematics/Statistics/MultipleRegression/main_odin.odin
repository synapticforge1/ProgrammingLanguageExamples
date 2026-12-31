// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_rs.rs (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
package main

import "core:fmt"

transpose :: proc(m: [$R][$C]f64) -> (result: [C][R]f64) {
	for i in 0 ..< R {
		for j in 0 ..< C {
			result[j][i] = m[i][j]
		}
	}
	return
}

matrix_multiply :: proc(a: [$R][$K]f64, b: [K][$C]f64) -> (result: [R][C]f64) {
	for i in 0 ..< R {
		for j in 0 ..< C {
			for k in 0 ..< K {
				result[i][j] += a[i][k] * b[k][j]
			}
		}
	}
	return
}

inverse :: proc(m: [$N][N]f64) -> (result: [N][N]f64) {
	augmented: [N][2 * N]f64
	for i in 0 ..< N {
		for j in 0 ..< N {
			augmented[i][j] = m[i][j]
		}
		augmented[i][i + N] = 1.0
	}

	// Gaussian elimination
	for i in 0 ..< N {
		max_el := abs(augmented[i][i])
		max_row := i
		for k in i + 1 ..< N {
			if abs(augmented[k][i]) > max_el {
				max_el = abs(augmented[k][i])
				max_row = k
			}
		}

		augmented[i], augmented[max_row] = augmented[max_row], augmented[i]

		for k in i + 1 ..< N {
			factor := augmented[k][i] / augmented[i][i]
			for j in i ..< 2 * N {
				augmented[k][j] -= factor * augmented[i][j]
			}
		}
	}

	// Back substitution
	#reverse for _, i in augmented {
		for j := i - 1; j >= 0; j -= 1 {
			factor := augmented[j][i] / augmented[i][i]
			for k in i ..< 2 * N {
				augmented[j][k] -= factor * augmented[i][k]
			}
		}
		divisor := augmented[i][i]
		for j in i ..< 2 * N {
			augmented[i][j] /= divisor
		}
	}

	for i in 0 ..< N {
		for j in 0 ..< N {
			result[i][j] = augmented[i][j + N]
		}
	}
	return
}

main :: proc() {
	height := [15]f64{1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83}
	weight := [15]f64{52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46}

	x: [15][3]f64 // X matrix: [1.0, h, h^2]
	y: [15][1]f64 // y matrix: [w]
	for h, i in height {
		x[i] = {1.0, h, h * h}
		y[i] = {weight[i]}
	}

	xt := transpose(x)
	xtx := matrix_multiply(xt, x)
	xtx_inv := inverse(xtx)
	xtx_inv_xt := matrix_multiply(xtx_inv, xt)
	result := matrix_multiply(xtx_inv_xt, y)

	fmt.printfln("[%.4f %.4f %.4f]", result[0][0], result[1][0], result[2][0])
}
