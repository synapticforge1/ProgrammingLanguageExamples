// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

var a = []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}

func main() {
    fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
    selectionSort(a)
    fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
}

func selectionSort(a []int) {
    last := len(a) - 1
    for i := 0; i < last; i++ {
        aMin := a[i]
        iMin := i
        for j := i + 1; j < len(a); j++ {
            if a[j] < aMin {
                aMin = a[j]
                iMin = j
            }
        }
        a[i], a[iMin] = aMin, a[i]
    }
}
