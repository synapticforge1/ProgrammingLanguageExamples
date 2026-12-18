// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Adapted from the Rosetta Code Odin solution (GFDL 1.3), updated for the current os API and the shared test data (strips each line, prints a last line without newline). See ATTRIBUTION.md.
package main

import "core:os"
import "core:fmt"
import "core:bufio"
import "core:strings"

main :: proc() {
  f, err := os.open("rsc/input.txt")
  assert(err == nil, "Could not open file")
  defer os.close(f)

  r: bufio.Reader
  buffer: [1024]byte
  bufio.reader_init_with_buf(&r, os.to_stream(f), buffer[:])
  defer bufio.reader_destroy(&r)

  for {
    line, err := bufio.reader_read_string(&r, '\n', context.allocator)
    defer delete(line, context.allocator)
    if len(line) == 0 && err != nil do break

    fmt.println(strings.trim_space(line))
    if err != nil do break
  }
}
