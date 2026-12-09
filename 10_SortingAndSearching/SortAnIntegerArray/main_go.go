// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
	"strings"
)

func show(nums []int) {
	s := make([]string, len(nums))
	for i, n := range nums {
		s[i] = fmt.Sprint(n)
	}
	fmt.Println(strings.Join(s, " "))
}

func main() {
	nums := []int{2, 4, 3, 1, 2}
	show(nums)
	sort.Ints(nums)
	show(nums)
}
