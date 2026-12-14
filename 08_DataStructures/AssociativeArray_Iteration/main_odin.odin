// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	my_map := make(map[string]int)
	defer delete(my_map)
	my_map["hello"] = 13
	my_map["world"] = 31
	my_map["!"] = 71
	// Odin maps are unordered, so the insertion order is kept apart
	order := [?]string{"hello", "world", "!"}

	// iterating over key-value pairs:
	for key in order {
		fmt.printfln("key = %s, value = %d", key, my_map[key])
	}

	// iterating over keys:
	for key in order {
		fmt.printfln("key = %s", key)
	}
	for key in order {
		fmt.printfln("key = %s", key)
	}

	// iterating over values:
	for key in order {
		fmt.printfln("value = %d", my_map[key])
	}
}
