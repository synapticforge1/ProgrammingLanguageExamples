// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math/rand"
	"sort"
	"strings"
)

func show(a []int) {
	s := make([]string, len(a))
	for i, v := range a {
		s[i] = fmt.Sprint(v)
	}
	fmt.Println(strings.Join(s, " "))
}

func main() {
	list := []int{4, 2, 5, 1, 3, 2}
	show(list)
	temp := make([]int, len(list))
	copy(temp, list)
	for !sort.IntsAreSorted(temp) {
		for i, v := range rand.Perm(len(list)) {
			temp[i] = list[v]
		}
	}
	show(temp)
}
