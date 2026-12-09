package main

import (
	"fmt"
	"math/big"
)

func calc(fun func(int) (*big.Int, *big.Int), n int) *big.Rat {
	temp := new(big.Rat).SetInt64(0)
	for ni := n + 1; ni > 0; ni-- {
		a, b := fun(ni)
		temp.Quo(new(big.Rat).SetInt(b), new(big.Rat).SetInt(a).Add(new(big.Rat).SetInt(a), temp))
	}
	a0, _ := fun(0)
	return new(big.Rat).Add(new(big.Rat).SetInt(a0), temp)
}

func fsqrt2(n int) (*big.Int, *big.Int) {
	if n > 0 {
		return big.NewInt(2), big.NewInt(1)
	}
	return big.NewInt(1), big.NewInt(1)
}

func fnapier(n int) (*big.Int, *big.Int) {
	if n > 0 {
		return big.NewInt(int64(n)), big.NewInt(int64(n - 1))
	}
	if n > 1 {
		return big.NewInt(2), big.NewInt(int64(n - 1))
	}
	return big.NewInt(2), big.NewInt(1)
}

func fpi(n int) (*big.Int, *big.Int) {
	if n > 0 {
		return big.NewInt(6), big.NewInt(int64((2*n - 1) * (2*n - 1)))
	}
	return big.NewInt(3), big.NewInt(1)
}

func main() {
	fmt.Println(calc(fsqrt2, 200).FloatString(50))
	fmt.Println(calc(fnapier, 200).FloatString(50))
	fmt.Println(calc(fpi, 200).FloatString(50))
}
