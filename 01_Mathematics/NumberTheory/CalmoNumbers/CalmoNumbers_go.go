package main

import (
	"fmt"
	"sort"
)

const LIMIT = 1000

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

func eligibleDivisors(n int) []int {
	if n < 1 {
		return []int{}
	}
	var divs []int
	k := 1
	if n%2 != 0 {
		k = 2
	}
	for i := k + 1; i*i <= n; i += k {
		if n%i == 0 {
			divs = append(divs, i)
			j := n / i
			if j != i {
				divs = append(divs, j)
			}
		}
	}
	if len(divs) > 1 {
		sort.Ints(divs)
	}
	return divs
}

func main() {
	fmt.Println("Calmo numbers under 1,000:")
	fmt.Println("Number  Eligible divisors           Partial sums")
	fmt.Println("------------------------------------------------")

	for i := 2; i < LIMIT; i++ {
		ed := eligibleDivisors(i)
		edc := len(ed)
		if edc == 0 || edc%3 != 0 {
			continue
		}
		isCalmo := true
		var ps []int

		for j := 0; j < edc; j += 3 {
			sum := ed[j] + ed[j+1] + ed[j+2]
			if !isPrime(sum) {
				isCalmo = false
				break
			}
			ps = append(ps, sum)
		}

		if isCalmo {
			fmt.Printf("%3d     [", i)
			for j, val := range ed {
				if j != edc-1 {
					fmt.Printf("%d, ", val)
				} else {
					fmt.Printf("%d", val)
				}
			}
			fmt.Printf("]  \t[")
			for j, val := range ps {
				if j != len(ps)-1 {
					fmt.Printf("%d, ", val)
				} else {
					fmt.Printf("%d", val)
				}
			}
			fmt.Println("]")
		}
	}
}
