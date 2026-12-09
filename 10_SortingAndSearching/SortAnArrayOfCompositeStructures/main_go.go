// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
)

type pair struct {
	name, value string
}
type csArray []pair

// three methods satisfy sort.Interface
func (a csArray) Less(i, j int) bool { return a[i].name < a[j].name }
func (a csArray) Len() int           { return len(a) }
func (a csArray) Swap(i, j int)      { a[i], a[j] = a[j], a[i] }

var x = csArray{
	pair{"David", "Manager"},
	pair{"Alice", "Sales"},
	pair{"Joanna", "Director"},
	pair{"Henry", "Admin"},
	pair{"Tim", "Sales"},
	pair{"Juan", "Admin"},
}

func main() {
	sort.Sort(x)
	for _, p := range x {
		fmt.Printf("%-6s : %s\n", p.name, p.value)
	}
}
