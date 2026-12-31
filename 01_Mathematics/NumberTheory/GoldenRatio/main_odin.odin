// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data and output format (the per-iteration lines are dropped; phi and the error printed with %.14g, 14 significant digits, D74). See ATTRIBUTION.md.
package golden
import "core:fmt"
import "core:math"
/* main block */
main :: proc() {
	iterate()
}
/* definitions */
iterate :: proc() {
	count := 0
	phi0: f64 = 1.0
	difference: f64 = 1.0
	phi1: f64
	for 1.0e-5 < difference {
		phi1 = 1.0 + (1.0 / phi0)
		difference = abs(phi1 - phi0)
		phi0 = phi1
		count += 1
	}
	fmt.printf("Final value of phi : %.14g\n", phi1)
	fmt.printf("Number of iterations : %d\n", count)
	fmt.printf("Error (approx) : %.14g\n", (phi1 - (0.5 * (1.0 + math.sqrt_f64(5.0)))))
}
