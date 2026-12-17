// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin zero-initialises every variable; a union's zero value is nil, which is how "undefined" is tested.
package main

import "core:fmt"

Value :: union {
	string,
	int,
}

check :: proc(name: Value, which: string) {
	if name == nil {
		fmt.println("name is undefined at", which, "check")
	}
}

main :: proc() {
	name: Value
	check(name, "first")
	name = "Chocolate"
	check(name, "second")
	name = nil
	check(name, "third")
	name = 42
	check(name, "fourth")
	fmt.println("Done")
}
