// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code Go solution (GFDL 1.3), reduced to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

// a set is a slice of ints
type set []int

func (s set) String() string {
	parts := make([]string, len(s))
	for i, e := range s {
		parts[i] = strconv.Itoa(e)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type sets []set

func (ss sets) String() string {
	parts := make([]string, len(ss))
	for i, e := range ss {
		parts[i] = e.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

// method required for task
func (s set) powerSet() sets {
	r := sets{set{}}
	for _, es := range s {
		fmt.Printf("r: %-55s e: %d\n", r, es)
		var u sets
		for _, er := range r {
			u = append(u, append(er[:len(er):len(er)], es))
		}
		r = append(r, u...)
	}
	return r
}

func main() {
	s := set{0, 1, 2, 3}
	ps := s.powerSet()
	fmt.Printf("\npowersetlist(%v) =\n  %v\n", s, ps)
}
