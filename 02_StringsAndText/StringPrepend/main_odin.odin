// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

main :: proc() {
	s := "12345678"
	s = strings.concatenate({"0", s})
	fmt.println(s)
}
