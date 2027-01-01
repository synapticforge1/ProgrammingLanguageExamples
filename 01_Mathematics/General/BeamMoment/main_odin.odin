// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
package main

import "core:fmt"

mom :: proc(w, l: f64) -> f64 {
	return w * l * l / 8
}

main :: proc() {
	beams := [][2]f64{{100.0, 10.0}, {20.0, 6.0}, {12.5, 4.0}, {1.5, 0.5}}
	for beam in beams {
		w, l := beam[0], beam[1]
		fmt.printfln("w = %.6f, l = %.6f: moment = %.6f", w, l, mom(w, l))
	}
}
