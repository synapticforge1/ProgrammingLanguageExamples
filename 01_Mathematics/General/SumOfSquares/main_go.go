// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

var v = []int{1, 2, 3, 4, 5}

func sumSquares(a []int) int {
    sum := 0
    for _, x := range a {
        sum += x * x
    }
    return sum
}

func fold(a []int, f func(int, int) int) int {
    acc := 0
    for _, x := range a {
        acc = f(acc, x)
    }
    return acc
}

func main() {
    var sum int
    for _, x := range v {
        sum += x * x
    }
    fmt.Println(sum)
    fmt.Println(sumSquares(v))
    fmt.Println(fold(v, func(s, x int) int { return s + x*x }))
    fmt.Println(sumSquares(nil))
}
