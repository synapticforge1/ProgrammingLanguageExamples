// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

// The following function satisfies the task for all integer
// and floating point types, by changing the type definition appropriately.
type numericType int

func lessNT(a, b []numericType) bool {
	l := len(a)
	if len(b) < l {
		l = len(b)
	}
	for i := 0; i < l; i++ {
		if a[i] != b[i] {
			return a[i] < b[i]
		}
	}
	return l < len(b)
}

var lists = [][]numericType{
	{1, 2, 3, 4, 5},
	{1, 2, 1, 5, 2, 2},
	{1, 2, 1, 5, 2},
	{1, 2, 1, 5, 2},
	{1, 2, 1, 3, 2},
	{1, 2, 0, 4, 4, 0, 0, 0},
	{1, 2, 0, 4, 4, 1, 0, 0},
}

func show(a []numericType) string {
	s := make([]string, len(a))
	for i, v := range a {
		s[i] = fmt.Sprint(v)
	}
	return "[" + strings.Join(s, ", ") + "]"
}

func main() {
	for i, l := range lists {
		fmt.Printf("list%d : %s\n", i+1, show(l))
	}
	fmt.Println()
	for i := 0; i+1 < len(lists); i++ {
		// a > b  <=>  b < a
		r := "False"
		if lessNT(lists[i+1], lists[i]) {
			r = "True"
		}
		fmt.Printf("list%d > list%d = %s\n", i+1, i+2, r)
	}
}
