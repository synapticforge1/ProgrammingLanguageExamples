// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
	"time"
)

func main() {
	values := []uint64{3, 1, 4, 1, 5, 9, 2, 6}
	strs := make([]string, len(values))
	for i, v := range values {
		strs[i] = fmt.Sprint(v)
	}
	fmt.Println(strings.Join(strs, " "))

	out := make(chan uint64)
	for _, i := range values {
		go func(n uint64) {
			time.Sleep(time.Duration(n) * 50 * time.Millisecond)
			out <- n
		}(i)
	}
	for range values {
		fmt.Print(<-out, " ")
	}
	fmt.Println()
}
