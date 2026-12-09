package main

import (
	"fmt"
	"math/big"
)

func main() {
	// Calculate 5**4**3**2 using big.Int for arbitrary precision arithmetic
	base := big.NewInt(5)
	exponent1 := big.NewInt(4)
	exponent2 := big.NewInt(3)
	exponent3 := big.NewInt(2)

	// Calculate 4**3**2
	exp1Exp2 := new(big.Int).Exp(exponent1, exponent2, nil)
	exp1Exp2Exp3 := new(big.Int).Exp(exp1Exp2, exponent3, nil)

	// Calculate 5**(4**3**2)
	result := new(big.Int).Exp(base, exp1Exp2Exp3, nil)
	resultStr := result.String()

	// Get the length of the result
	length := len(resultStr)

	// Print the formatted result
	fmt.Printf("5**4**3**2 = %s...%s and has %d digits\n", resultStr[:20], resultStr[length-20:], length)
}
