// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

func insertionSort(a []int) {
    for i := 1; i < len(a); i++ {
        value := a[i]
        j := i - 1
        for j >= 0 && a[j] > value {
            a[j+1] = a[j]
            j = j - 1
        }
        a[j+1] = value
    }
}

func main() {
    list := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
    fmt.Println(strings.Trim(fmt.Sprint(list), "[]"))

    insertionSort(list)
    fmt.Println(strings.Trim(fmt.Sprint(list), "[]"))
}
