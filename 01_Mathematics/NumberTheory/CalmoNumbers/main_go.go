// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated because the rcu package it imports is not available here (properDivisors and isPrime are written out). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

func isPrime(n int) bool {
	if n < 2 {
		return false
	}
	if n%2 == 0 {
		return n == 2
	}
	if n%3 == 0 {
		return n == 3
	}
	d := 5
	for d*d <= n {
		if n%d == 0 {
			return false
		}
		d += 2
		if n%d == 0 {
			return false
		}
		d += 4
	}
	return true
}

// properDivisors returns the divisors of n below n, in ascending order (1 included).
func properDivisors(n int) []int {
	var divs []int
	if n < 2 {
		return divs
	}
	divs = append(divs, 1)
	for i := 2; i*i <= n; i++ {
		if n%i == 0 {
			divs = append(divs, i)
			if j := n / i; j != i {
				divs = append(divs, j)
			}
		}
	}
	sort.Ints(divs)
	return divs
}

func join(values []int) string {
	parts := make([]string, len(values))
	for k, v := range values {
		parts[k] = strconv.Itoa(v)
	}
	return strings.Join(parts, ", ")
}

func main() {
	const limit = 1000
	fmt.Println("Calmo numbers under 1,000:")
	fmt.Println("Number  Eligible divisors           Partial sums")
	fmt.Println("------------------------------------------------")
	for i := 2; i < limit; i++ {
		ed := properDivisors(i)[1:]
		l := len(ed)
		if l == 0 || l%3 != 0 {
			continue
		}
		isCalmo := true
		var ps []int
		for j := 0; j < l; j += 3 {
			sum := ed[j] + ed[j+1] + ed[j+2]
			if !isPrime(sum) {
				isCalmo = false
				break
			}
			ps = append(ps, sum)
		}
		if isCalmo {
			fmt.Printf("%3d     [%s]  \t[%s]\n", i, join(ed), join(ps))
		}
	}
}
