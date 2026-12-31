// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC page shows the package "digit" and its test; here it is one main package that
// prints the five shared results (SumString and SumBig are kept as on the page).

package main

import (
	"fmt"
	"math/big"
	"strconv"
)

func SumString(n string, base int) (int, error) {
	i, ok := new(big.Int).SetString(n, base)
	if !ok {
		return 0, strconv.ErrSyntax
	}
	if i.Sign() < 0 {
		return 0, strconv.ErrRange
	}
	if i.BitLen() <= 64 {
		return Sum(i.Uint64(), base), nil
	}
	return SumBig(i, base), nil
}

func Sum(i uint64, base int) (sum int) {
	b64 := uint64(base)
	for ; i > 0; i /= b64 {
		sum += int(i % b64)
	}
	return
}

func SumBig(n *big.Int, base int) (sum int) {
	i := new(big.Int).Set(n)
	b := new(big.Int).SetUint64(uint64(base))
	r := new(big.Int)
	for i.BitLen() > 0 {
		i.DivMod(i, b, r)
		sum += int(r.Uint64())
	}
	return
}

func main() {
	fmt.Println(Sum(1, 10))
	fmt.Println(Sum(12345, 10))
	// SumString rejects a negative number, so the sign is dropped first (abs, as main_py.py does).
	fmt.Println(Sum(123045, 10))
	for _, s := range []string{"fe", "f0e"} {
		d, err := SumString(s, 16)
		if err != nil {
			panic(err)
		}
		fmt.Println(d)
	}
}
