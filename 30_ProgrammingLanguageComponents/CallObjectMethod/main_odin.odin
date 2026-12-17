// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// Odin has no methods: a procedure taking the object as its first parameter plays that part.
MyClass :: struct {}

instance_method :: proc(self: ^MyClass, s: string) {
	fmt.println(s)
}

static_method :: proc(s: string) {
	fmt.println(s)
}

main :: proc() {
	mc := MyClass{}
	instance_method(&mc, "Hello instance world!")
	static_method("Hello static world!")
}
