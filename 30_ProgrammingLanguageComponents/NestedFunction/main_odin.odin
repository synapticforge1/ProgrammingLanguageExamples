// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin procedures can be nested but cannot capture locals, so the inner procedure takes the outer function's
// counter by pointer.
package main

import "core:fmt"
import "core:strings"

make_list :: proc(separator: string) -> string {
	counter := 1

	make_item :: proc(counter: ^int, separator: string, item: string) -> string {
		result := fmt.tprintf("%d%s%s\n", counter^, separator, item)
		counter^ += 1
		return result
	}

	a := make_item(&counter, separator, "first")
	b := make_item(&counter, separator, "second")
	c := make_item(&counter, separator, "third")
	return strings.concatenate({a, b, c})
}

main :: proc() {
	fmt.print(make_list(". "))
}
