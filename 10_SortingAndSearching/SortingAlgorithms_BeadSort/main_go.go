// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
	"sync"
)

var a = []int{5, 3, 1, 7, 4, 1, 1, 20}
var aMax = 20

const bead = 'o'

func show(a []int) {
	s := make([]string, len(a))
	for i, v := range a {
		s[i] = fmt.Sprint(v)
	}
	fmt.Println(strings.Join(s, " "))
}

func main() {
	show(a)
	beadSort()
	show(a)
}

func beadSort() {
	// All space in the abacus = aMax poles x len(a) rows.
	all := make([]byte, aMax*len(a))
	// Slice up space by pole.  (The space could be sliced by row instead,
	// but slicing by pole seemed a more intuitive model of a physical abacus.)
	abacus := make([][]byte, aMax)
	for pole, space := 0, all; pole < aMax; pole++ {
		abacus[pole] = space[:len(a)]
		space = space[len(a):]
	}
	// Use a sync.Waitgroup as the checkpoint mechanism.
	var wg sync.WaitGroup
	// Place beads for each number concurrently. (Presumably beads can be
	// "snapped on" to the middle of a pole without disturbing neighboring
	// beads.)  Also note 'row' here is a row of the abacus.
	wg.Add(len(a))
	for row, n := range a {
		go func(row, n int) {
			for pole := 0; pole < n; pole++ {
				abacus[pole][row] = bead
			}
			wg.Done()
		}(row, n)
	}
	wg.Wait()
	// Now tip the abacus, letting beads fall on each pole concurrently.
	wg.Add(aMax)
	for _, pole := range abacus {
		go func(pole []byte) {
			// Track the top of the stack of beads that have already fallen.
			top := 0
			for row, space := range pole {
				if space == bead {
					pole[row] = 0
					pole[top] = bead
					top++
				}
			}
			wg.Done()
		}(pole)
	}
	wg.Wait()
	// Read out sorted numbers by row.
	for row := range a {
		x := 0
		for pole := 0; pole < aMax && abacus[pole][row] == bead; pole++ {
			x++
		}
		a[len(a)-1-row] = x
	}
}
