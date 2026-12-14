// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	arr := [?]string{"foo", "bar", "baz", "biff"}
	fmt.printfln("the array has %v elements", len(arr))
}
