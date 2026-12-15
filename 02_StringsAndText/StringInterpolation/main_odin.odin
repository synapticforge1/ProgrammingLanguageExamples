// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	extra := "little"
	fmt.printfln("Mary had a %s lamb.", extra)
}
