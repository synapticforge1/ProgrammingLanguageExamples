// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Point :: struct {
	x: f64,
	y: f64,
}

main :: proc() {
	p := Point{1.0, 2.5}
	fmt.printfln("x=%.1f, y=%.1f", p.x, p.y)
}
