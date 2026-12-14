// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

get_code :: proc(c: byte) -> int {
	switch c {
	case 'B', 'F', 'P', 'V': return 1
	case 'C', 'G', 'J', 'K', 'Q', 'S', 'X', 'Z': return 2
	case 'D', 'T': return 3
	case 'L': return 4
	case 'M', 'N': return 5
	case 'R': return 6
	case 'H', 'W': return -1
	}
	return 0
}

upper :: proc(c: byte) -> byte {
	if c >= 'a' && c <= 'z' {
		return c - 32
	}
	return c
}

soundex :: proc(s: string) -> [4]byte {
	out := [4]byte{'0', '0', '0', '0'}
	out[0] = upper(s[0])
	prev := get_code(out[0])
	count := 1
	for i := 1; i < len(s); i += 1 {
		if count == 4 {
			break
		}
		curr := get_code(upper(s[i]))
		if curr > 0 && curr != prev {
			out[count] = byte('0' + curr)
			count += 1
		}
		if curr != -1 {
			prev = curr
		}
	}
	return out
}

main :: proc() {
	names := [?]string{"Ashcraft", "Ashcroft", "Gauss", "Ghosh", "Hilbert", "Heilbronn", "Lee", "Lloyd",
		"Moses", "Pfister", "Robert", "Rupert", "Rubin", "Tymczak", "Soundex", "Example"}
	codes := [?]string{"A261", "A261", "G200", "G200", "H416", "H416", "L000", "L300",
		"M220", "P236", "R163", "R163", "R150", "T522", "S532", "E251"}
	for name, i in names {
		got := soundex(name)
		fmt.printf("%-9s -> %s -> %v\n", name, codes[i], string(got[:]) == codes[i])
	}
}
