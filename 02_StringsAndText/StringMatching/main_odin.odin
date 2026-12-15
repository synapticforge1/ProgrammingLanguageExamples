// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

tf :: proc(b: bool) -> string {
  return "True" if b else "False"
}

main :: proc() {

  s := "abracadabra"
  s1 := "abra"

  fmt.printfln("%s begins with %s: %s", s, s1, tf(strings.has_prefix(s, s1)))
  fmt.printfln("%s ends with %s: %s", s, s1, tf(strings.has_suffix(s, s1)))

  ndx := strings.index(s, s1)
  if ndx > -1 {
    fmt.printf("%s contains %s at these indices: %d", s, s1, ndx)
    ndx += 1
    for ndx < len(s) {
      found := strings.index(s[ndx:], s1)
      if found > -1 {
        fmt.printf(", %d", found+ndx)
        ndx += found+1
      } else {
        break
      }
    }
    fmt.println()
  } else {
    fmt.printfln("%s does not contain %s.", s, s1)
  }
}
