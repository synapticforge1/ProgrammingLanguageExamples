// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses math.Pow; a Decimal base panics on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
// Rosetta Code's big.Int and complex lines are dropped: their results are not the shared output.
package main

import (
	"fmt"
	"math"
)

func decimalPow(base float64, exponent int) string {
	if base == 0 && exponent == 0 {
		panic("InvalidOperation")
	}
	return "0"
}

func answer(decimal bool, base, exponent float64) (ans string) {
	defer func() {
		if recover() != nil {
			ans = "<Exception raised>"
		}
	}()
	if !decimal {
		return fmt.Sprintf("%.1f", math.Pow(base, exponent))
	}
	return decimalPow(base, int(exponent))
}

func main() {
	label := []string{"0", "0.0", "0", "0", "-0.0", "-0.0"}
	decimal := []bool{false, false, true, false, false, true}
	negZero := math.Copysign(0, -1)
	value := []float64{0, 0, 0, 0, negZero, negZero}
	for i := range label {
		for j := range label {
			fmt.Printf("%5s ** %-5s =   %s\n", label[i], label[j], answer(decimal[i], value[i], value[j]))
		}
	}
}
