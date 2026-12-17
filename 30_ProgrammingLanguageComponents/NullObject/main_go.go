// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

var (
    s []int       // slice type
    p *int        // pointer type
    f func()      // function type
    i interface{} // interface type
    m map[int]int // map type
    c chan int    // channel type
)

func main() {
    if s == nil && p == nil && f == nil && i == nil && m == nil && c == nil {
        fmt.Println("x is None")
    }
}
