// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"

main :: proc() {
	data, err := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if err != nil {
		os.exit(1)
	}

	frequency: [26]int
	for ch in data {
		if ch >= 'a' && ch <= 'z' {
			frequency[ch - 'a'] += 1
		} else if ch >= 'A' && ch <= 'Z' {
			frequency[ch - 'A'] += 1
		}
	}

	for i in 0 ..< 26 {
		fmt.printfln("%c=%d", 'a' + rune(i), frequency[i])
	}
}
