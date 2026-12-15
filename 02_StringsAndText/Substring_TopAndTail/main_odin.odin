// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	words := [?]string{"knights", "socks", "brooms"}
	for s in words {
		// strip first character, strip last character, strip both
		fmt.printfln("['%s', '%s', '%s']", s[1:], s[:len(s)-1], s[1:len(s)-1])
	}
}
