// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:os"
import "core:fmt"

main :: proc() {
  for arg, i in os.args[1:] {
    fmt.printf("argument #%d is %s\n", i, arg)
  }
}
