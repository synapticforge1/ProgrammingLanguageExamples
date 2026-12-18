// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed for the current toolchain: os.read_entire_file is gone; os.read_entire_file_from_path replaces it.
package main

import "core:os"
import "core:fmt"

main :: proc() {
  data, err := os.read_entire_file_from_path("rsc/input.txt", context.allocator)
  assert(err == nil, "Could not open file")
  defer delete(data)

  fmt.println(string(data))
}
