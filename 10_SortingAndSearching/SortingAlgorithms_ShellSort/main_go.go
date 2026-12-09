// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

var a = []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}

func main() {
	fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
	for inc := len(a) / 2; inc > 0; inc = (inc + 1) * 5 / 11 {
		for i := inc; i < len(a); i++ {
			j, temp := i, a[i]
			for ; j >= inc && a[j-inc] > temp; j -= inc {
				a[j] = a[j-inc]
			}
			a[j] = temp
		}
	}
	fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
}
