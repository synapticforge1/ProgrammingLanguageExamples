// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no methods or reflection on procedures: they are registered by name in a map and looked up at run time.
package main

import "core:fmt"

Example :: struct {}

example_foo :: proc(self: ^Example, x: int) -> int {
	return 42 + x
}

main :: proc() {
	example := Example{}
	methods := make(map[string]proc(self: ^Example, x: int) -> int)
	defer delete(methods)
	methods["foo"] = example_foo

	name := "foo"
	if m, ok := methods[name]; ok {
		fmt.println(m(&example, 5))
	}
}
