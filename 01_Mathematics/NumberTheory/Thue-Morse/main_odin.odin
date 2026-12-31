// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

main :: proc() {
	m := strings.builder_make()
	strings.write_byte(&m, '0')
	fmt.println(strings.to_string(m))
	for _ in 0 ..< 6 {
		n := strings.builder_len(m)
		for j in 0 ..< n {
			strings.write_byte(&m, strings.to_string(m)[j] == '0' ? '1' : '0')
		}
		fmt.println(strings.to_string(m))
	}
}
