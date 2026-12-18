// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to walk rsc, sort and print bare names. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:path/filepath"
import "core:slice"

main :: proc() {
  matches, _err := filepath.glob("rsc/*.mp3")
  slice.sort(matches)
  for match in matches do fmt.println(filepath.base(match))
}
