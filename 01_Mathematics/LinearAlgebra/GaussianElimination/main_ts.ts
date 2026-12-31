// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): the list items are separated by ", ". Changed (D74): each value is rounded to 14 significant digits (fmt), because the last digits depend on how the compiler orders the arithmetic. Changed (D18): the time goes to stderr, so stdout is deterministic.
// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
	const s = String(Number(x.toPrecision(14)));
	return /[.e]/.test(s) ? s : s + ".0";
}

// @ts-ignore
import { hrtime } from "node:process";

// Lower Upper Solver
function lusolve(A: number[][], b: number[], update: boolean): number[] | undefined {
	var lu = ludcmp(A, update)
	if (lu === undefined) return // Singular Matrix!
	return lubksb(lu, b, update)
}
 
// Lower Upper Decomposition
function ludcmp(A: number[][], update: boolean): { A: number[][], idx: number[], d: boolean } | undefined {
	// A is a matrix that we want to decompose into Lower and Upper matrices.
	var d = true
	var n = A.length
	var idx: number[] = new Array(n) // Output vector with row permutations from partial pivoting
	var vv: number[]  = new Array(n)  // Scaling information
 
	for (var i = 0; i < n; i++) {
		var max = 0
		for (var j = 0; j < n; j++) {
			var temp = Math.abs(A[i][j])
			if (temp > max) max = temp
		}
		if (max == 0) return // Singular Matrix!
		vv[i] = 1 / max // Scaling
	}
 
	if (!update) { // make a copy of A 
		var Acpy = new Array(n)
		for (var i = 0; i < n; i++) {		
			var Ai = A[i] 
			var Acpyi = new Array(Ai.length)
			for (var j = 0; j < Ai.length; j += 1) Acpyi[j] = Ai[j]
			Acpy[i] = Acpyi
		}
		A = Acpy
	}
 
	var tiny = 1e-20 // in case pivot element is zero
	for (var i = 0; ; i++) {
		for (var j = 0; j < i; j++) {
			var sum = A[j][i]
			for (var k = 0; k < j; k++) sum -= A[j][k] * A[k][i];
			A[j][i] = sum
		}
		var jmax = 0
		var max = 0;
		for (var j = i; j < n; j++) {
			var sum = A[j][i]
			for (var k = 0; k < i; k++) sum -= A[j][k] * A[k][i];
			A[j][i] = sum
			var temp = vv[j] * Math.abs(sum)
			if (temp >= max) {
				max = temp
				jmax = j
			}
		}
		if (i <= jmax) {
			for (var j = 0; j < n; j++) {
				var temp = A[jmax][j]
				A[jmax][j] = A[i][j]
				A[i][j] = temp
			}
			d = !d;
			vv[jmax] = vv[i]
		}
		idx[i] = jmax;
		if (i == n - 1) break;
		var temp = A[i][i]
		if (temp == 0) A[i][i] = temp = tiny
		temp = 1 / temp
		for (var j = i + 1; j < n; j++) A[j][i] *= temp
	}
	return { A: A, idx: idx, d: d }
}
 
// Lower Upper Back Substitution
function lubksb(lu: { A: number[][], idx: number[], d: boolean }, b: number[], update: boolean): number[] {
	// solves the set of n linear equations A*x = b.
	// lu is the object containing A, idx and d as determined by the routine ludcmp.
	var A = lu.A
	var idx = lu.idx
	var n = idx.length
 
	if (!update) { // make a copy of b
		var bcpy = new Array(n) 
		for (var i = 0; i < b.length; i += 1) bcpy[i] = b[i]
		b = bcpy
	}
 
	for (var ii = -1, i = 0; i < n; i++) {
		var ix = idx[i]
		var sum = b[ix]
		b[ix] = b[i]
		if (ii > -1)
			for (var j = ii; j < i; j++) sum -= A[i][j] * b[j]
		else if (sum)
			ii = i
		b[i] = sum
	}
	for (var i = n - 1; i >= 0; i--) {
		var sum = b[i]
		for (var j = i + 1; j < n; j++) sum -= A[i][j] * b[j]
		b[i] = sum / A[i][i]
	}
	return b // solution vector x
}

(function main() {
	// Reporting the execution time in nanoseconds
	const start = hrtime.bigint();
	const solution = lusolve(
		[
			[1.00, 0.00, 0.00,  0.00,  0.00,   0.00],
			[1.00, 0.63, 0.39,  0.25,  0.16,   0.10],
			[1.00, 1.26, 1.58,  1.98,  2.49,   3.13],
			[1.00, 1.88, 3.55,  6.70, 12.62,  23.80],
			[1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
			[1.00, 3.14, 9.87, 31.01, 97.41, 306.02]
		],
		[-0.01, 0.61, 0.91,  0.99,  0.60,   0.02],
		false
	)
	const end = hrtime.bigint();
	console.log(`[${solution!.map(fmt).join(", ")}]`);
	console.error("Time:", (end - start).toString(), "nanoseconds");
})();