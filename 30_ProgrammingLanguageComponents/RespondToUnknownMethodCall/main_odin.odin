// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no objects or method-missing hook: an "object" is a map of names to procedures, and call answers a name not in it.
package main

import "core:fmt"
import "core:strings"

Example :: struct {
	methods: map[string]proc(),
}

foo :: proc() { fmt.println("this is foo") }
bar :: proc() { fmt.println("this is bar") }

call :: proc(ex: Example, name: string, args: ..string) {
	if m, ok := ex.methods[name]; ok {
		m()
		return
	}
	fmt.printfln("tried to handle unknown method %s", name)
	if len(args) != 0 {
		fmt.printfln("it had arguments: ('%s'%s)", strings.join(args, "', '", context.temp_allocator), len(args) == 1 ? "," : "")
	}
}

main :: proc() {
	example := Example{}
	example.methods["foo"] = foo
	example.methods["bar"] = bar
	call(example, "foo")
	call(example, "bar")
	call(example, "grill")
	call(example, "ding", "dong")
}
