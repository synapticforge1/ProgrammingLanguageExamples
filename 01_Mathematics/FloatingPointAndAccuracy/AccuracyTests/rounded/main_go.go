// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// math.Round sends a half away from zero: 2.5 gives 3, -2.5 gives -3. math.RoundToEven is the other choice.
package main

import (
	"fmt"
	"math"
)

func sciround(value float64, sigfigs int) float64 {
	if value == 0 {
		return 0
	}
	sign := 1.0
	if value < 0 {
		sign = -1.0
	}
	absValue := math.Abs(value)
	exponent := int(math.Floor(math.Log10(absValue) + 1))
	pow10 := func(n int) float64 { return math.Pow(10, float64(n)) }
	sigfigp1 := int64(math.Trunc(absValue*pow10(sigfigs-exponent+1))) - int64(math.Trunc(absValue*pow10(sigfigs-exponent)))*10
	sigfig := int64(math.Trunc(absValue*pow10(sigfigs-exponent))) - int64(math.Trunc(absValue*pow10(sigfigs-exponent-1)))*10
	var wholenumber float64
	if sigfigp1 == 5 && sigfig%2 == 0 {
		wholenumber = math.Floor(absValue * pow10(sigfigs-exponent))
	} else {
		wholenumber = math.Round(absValue * pow10(sigfigs-exponent))
	}
	return sign * wholenumber / pow10(sigfigs-exponent)
}

func main() {
	const digt = 10
	numerators := []float64{
		1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
		56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006,
	}
	for _, num := range numerators {
		fmt.Println(sciround(num/9.0, digt))
		if num <= 18 {
			fmt.Println(sciround(num/7.0, digt))
		}
	}
}
