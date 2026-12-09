// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

func main() {
    a := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
    fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
    gnomeSort(a)
    fmt.Println(strings.Trim(fmt.Sprint(a), "[]"))
}

func gnomeSort(a []int) {
    for i, j := 1, 2; i < len(a); {
        if a[i-1] > a[i] {
            a[i-1], a[i] = a[i], a[i-1]
            i--
            if i > 0 {
                continue
            }
        }
        i = j
        j++
    }
}
