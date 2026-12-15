// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

main :: proc() {
	infos, err := os.read_all_directory_by_path(".", context.allocator)
	if err != nil {
		fmt.eprintln("error:", err)
		os.exit(1)
	}
	names := make([dynamic]string)
	for info in infos {
		append(&names, info.name)
	}
	slice.sort_by(names[:], proc(a, b: string) -> bool { return strings.compare(a, b) < 0 })
	for n in names {
		fmt.println(n)
	}
}
