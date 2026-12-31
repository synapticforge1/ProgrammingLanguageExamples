// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Transliterated from main_kt.kt (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

tf :: proc(b: bool) -> string {
	return b ? "true" : "false"
}

show :: proc(x: f64) {
	fmt.println(tf(math.is_inf(x)))
	fmt.println(tf(!math.is_inf(x) && !math.is_nan(x)))
	fmt.printfln("%s %s", tf(x < 0), tf(x > 0))
}

main :: proc() {
	p := math.inf_f64(1)  // +∞
	show(p)
	show(-p)              // -∞
}
