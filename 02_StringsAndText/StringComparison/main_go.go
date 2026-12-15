// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"cmp"
	"fmt"
)

func show(v any) string {
	if s, ok := v.(string); ok {
		return "'" + s + "'"
	}
	return fmt.Sprint(v)
}

// Go's operators compare strings bytewise and numbers numerically.
func compare[T cmp.Ordered](a, b T) {
	fmt.Println()
	if a < b {
		fmt.Println(show(a), "is strictly less than", show(b))
	}
	if a <= b {
		fmt.Println(show(a), "is less than or equal to", show(b))
	}
	if a > b {
		fmt.Println(show(a), "is strictly greater than", show(b))
	}
	if a >= b {
		fmt.Println(show(a), "is greater than or equal to", show(b))
	}
	if a == b {
		fmt.Println(show(a), "is equal to", show(b))
	}
	if a != b {
		fmt.Println(show(a), "is not equal to", show(b))
	}
}

func main() {
	compare("YUP", "YUP")
	compare("BALL", "BELL")
	compare("24", "123")
	compare(24, 123)
	compare(5, 5)
}
