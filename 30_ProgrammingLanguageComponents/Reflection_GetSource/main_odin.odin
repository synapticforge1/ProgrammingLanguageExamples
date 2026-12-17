// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin reflection: #location(proc) gives the file, line and column where a procedure is defined; #procedure is its name.
package main

import "core:fmt"
import "core:path/filepath"

some_func :: proc() -> string {
	return #procedure
}

main :: proc() {
	loc := #location(some_func)
	fmt.println("Name of function :", some_func())
	fmt.println("Name of file     :", filepath.base(loc.file_path))
	fmt.println("Line number      :", loc.line)
}
