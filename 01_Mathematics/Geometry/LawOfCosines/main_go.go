// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's solve() is kept; each triple is now sorted, the list is sorted and printed as main_py.py prints it.
package main

import (
	"fmt"
	"sort"
	"strings"
)

type triple struct{ a, b, c int }

var squares13 = make(map[int]int, 13)
var squares10000 = make(map[int]int, 10000)

func init() {
	for i := 1; i <= 13; i++ {
		squares13[i*i] = i
	}
	for i := 1; i <= 10000; i++ {
		squares10000[i*i] = i
	}
}

func solve(angle, maxLen int, allowSame bool) []triple {
	var solutions []triple
	for a := 1; a <= maxLen; a++ {
		for b := a; b <= maxLen; b++ {
			lhs := a*a + b*b
			if angle != 90 {
				switch angle {
				case 60:
					lhs -= a * b
				case 120:
					lhs += a * b
				default:
					panic("Angle must be 60, 90 or 120 degrees")
				}
			}
			switch maxLen {
			case 13:
				if c, ok := squares13[lhs]; ok {
					if !allowSame && a == b && b == c {
						continue
					}
					solutions = append(solutions, sorted(a, b, c))
				}
			case 10000:
				if c, ok := squares10000[lhs]; ok {
					if !allowSame && a == b && b == c {
						continue
					}
					solutions = append(solutions, sorted(a, b, c))
				}
			default:
				panic("Maximum length must be either 13 or 10000")
			}
		}
	}
	sort.Slice(solutions, func(i, j int) bool {
		x, y := solutions[i], solutions[j]
		if x.a != y.a {
			return x.a < y.a
		}
		if x.b != y.b {
			return x.b < y.b
		}
		return x.c < y.c
	})
	return solutions
}

func sorted(a, b, c int) triple {
	t := []int{a, b, c}
	sort.Ints(t)
	return triple{t[0], t[1], t[2]}
}

func main() {
	fmt.Println("Integer triangular triples for sides 1..13:")
	for _, angle := range []int{90, 60, 120} {
		solutions := solve(angle, 13, true)
		parts := make([]string, len(solutions))
		for i, t := range solutions {
			parts[i] = fmt.Sprintf("(%d, %d, %d)", t.a, t.b, t.c)
		}
		fmt.Printf("  %3d degrees has %d solutions:\n    [%s]\n", angle, len(solutions), strings.Join(parts, ", "))
	}
	fmt.Println("Extra credit:", len(solve(60, 10000, false)))
}
