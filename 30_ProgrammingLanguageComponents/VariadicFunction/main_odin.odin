// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

print_all :: proc(things: ..string) {
	// "things" is a []string
	for x in things {
		fmt.println(x)
	}
}

main :: proc() {
	print_all("Mary", "had", "a", "little", "lamb")
	args := []string{"Rosetta", "Code", "Is", "Awesome!"}
	print_all(..args)
}
