// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

insertion_sort :: proc(a: []int) {
    for i in 1..<len(a) {
        value := a[i]
        j := i - 1
        for j >= 0 && a[j] > value {
            a[j+1] = a[j]
            j -= 1
        }
        a[j+1] = value
    }
}

show :: proc(a: []int) {
    for v, i in a {
        if i > 0 { fmt.print(" ") }
        fmt.print(v)
    }
    fmt.println()
}

main :: proc() {
    list := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
    show(list)
    insertion_sort(list)
    show(list)
}
