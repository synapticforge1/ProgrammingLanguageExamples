// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to print more types. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
  fmt.println("An int contains", size_of(int), "bytes.")
  fmt.println("An i32 contains", size_of(i32), "bytes.")
  fmt.println("A u8 contains", size_of(u8), "bytes.")
  fmt.println("An f64 contains", size_of(f64), "bytes.")
  fmt.println("A string contains", size_of(string), "bytes.")
  fmt.println("A []int slice contains", size_of([]int), "bytes.")
  a: [13]i32
  fmt.println("A [13]i32 array occupies", size_of(a), "bytes.")
}
