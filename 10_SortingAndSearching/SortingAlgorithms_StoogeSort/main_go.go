// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

var a = []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}

func main() {
	fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
	stoogesort(a)
	fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
}

func stoogesort(a []int) {
    last := len(a) - 1
    if a[last] < a[0] {
        a[0], a[last] = a[last], a[0]
    }
    if last > 1 {
        t := len(a) / 3
        stoogesort(a[:len(a)-t])
        stoogesort(a[t:])
        stoogesort(a[:len(a)-t])
    }
}
