// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

found: [dynamic]string

walk :: proc(dir: string, rel: string) {
	infos, err := os.read_all_directory_by_path(dir, context.allocator)
	if err != nil {
		fmt.eprintln("error:", err)
		os.exit(1)
	}
	for info in infos {
		path := info.name if rel == "" else strings.concatenate({rel, "/", info.name})
		sub := strings.concatenate({dir, "/", info.name})
		if info.type == .Directory {
			walk(sub, path)
		} else if strings.has_suffix(info.name, ".mp3") {
			append(&found, path)
		}
	}
}

main :: proc() {
	walk("rsc/music", "")
	slice.sort_by(found[:], proc(a, b: string) -> bool { return strings.compare(a, b) < 0 })
	for n in found {
		fmt.println(n)
	}
}
