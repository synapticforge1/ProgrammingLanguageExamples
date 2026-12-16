// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
package main

import "core:fmt"
import "core:strings"

f :: proc(a, b, sep: string) -> string {
	return strings.concatenate({a, sep, sep, b}, context.temp_allocator)
}

main :: proc() {
	fmt.println(f("Rosetta", "Code", ":"))
}
