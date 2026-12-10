// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Adapted from the Rosetta Code Odin solution (GFDL 1.3), updated for the shared test data and output. See ATTRIBUTION.md.
package main

import "core:slice"
import "core:fmt"

main :: proc() {
  hay_stack := []string{"Zig","Zag","Wally","Ronald","Bush","Krusty","Charlie","Bush","Bozo"}

  // Odin does not support exceptions.
  // For conditions requiring special processing during the execution of a program it is
  // encouraged to make that explicit through return values:
  for needle in ([]string{"Washington", "Bush"}) {
    index, found := slice.linear_search(hay_stack, needle)
    if found do fmt.printf("%d %s\n", index, needle)
    else do fmt.printf("%s is not in haystack\n", needle)
  }
}
