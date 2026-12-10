// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func maxl(hm []int) []int {
	res := make([]int, len(hm))
	max := 1
	for i := 0; i < len(hm); i++ {
		if hm[i] > max {
			max = hm[i]
		}
		res[i] = max
	}
	return res
}

func maxr(hm []int) []int {
	res := make([]int, len(hm))
	max := 1
	for i := len(hm) - 1; i >= 0; i-- {
		if hm[i] > max {
			max = hm[i]
		}
		res[i] = max
	}
	return res
}

func min(a, b []int) []int {
	res := make([]int, len(a))
	for i := 0; i < len(a); i++ {
		if a[i] >= b[i] {
			res[i] = b[i]
		} else {
			res[i] = a[i]
		}
	}
	return res
}

func diff(hm, min []int) []int {
	res := make([]int, len(hm))
	for i := 0; i < len(hm); i++ {
		if min[i] > hm[i] {
			res[i] = min[i] - hm[i]
		}
	}
	return res
}

func sum(a []int) int {
	res := 0
	for i := 0; i < len(a); i++ {
		res += a[i]
	}
	return res
}

func waterCollected(hm []int) int {
	maxr := maxr(hm)
	maxl := maxl(hm)
	min := min(maxr, maxl)
	diff := diff(hm, min)
	sum := sum(diff)
	return sum
}

func list(a []int) string {
	parts := make([]string, len(a))
	for i, v := range a {
		parts[i] = fmt.Sprint(v)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func show(tower []int) {
	n := len(tower)
	highestLeft := make([]int, n)
	highestRight := make([]int, n)
	waterLevel := make([]int, n)
	for i := 0; i < n; i++ {
		for k := 0; k < i; k++ {
			highestLeft[i] = max(highestLeft[i], tower[k])
		}
		for k := i + 1; k < n; k++ {
			highestRight[i] = max(highestRight[i], tower[k])
		}
		waterLevel[i] = max(min1(highestLeft[i], highestRight[i])-tower[i], 0)
	}
	fmt.Println("highest_left:  ", list(highestLeft))
	fmt.Println("highest_right: ", list(highestRight))
	fmt.Println("water_level:   ", list(waterLevel))
	fmt.Println("tower_level:   ", list(tower))
	fmt.Println("total_water:   ", waterCollected(tower))
	fmt.Println()
}

func min1(a, b int) int {
	if a < b {
		return a
	}
	return b
}

func main() {
	show([]int{1, 5, 3, 7, 2})
	show([]int{5, 3, 7, 2, 6, 4, 5, 9, 1, 2})
	show([]int{2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1})
	show([]int{5, 5, 5, 5})
	show([]int{5, 6, 7, 8})
	show([]int{8, 7, 7, 6})
	show([]int{6, 7, 10, 7, 6})
}
