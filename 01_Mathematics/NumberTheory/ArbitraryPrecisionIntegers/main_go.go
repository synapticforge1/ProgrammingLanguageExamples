// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math/big"
)

func main() {
	x := big.NewInt(2)
	x = x.Exp(big.NewInt(3), x, nil)
	x = x.Exp(big.NewInt(4), x, nil)
	x = x.Exp(big.NewInt(5), x, nil)
	str := x.String()
	fmt.Printf("5**4**3**2 = %s...%s and has %d digits\n",
		str[:20],
		str[len(str)-20:],
		len(str),
	)
}
