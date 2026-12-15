// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

multisplit :: proc(text: string, sep: []string) {
	lastmatch := 0
	i := 0
	first := true
	fmt.print("[")
	for i < len(text) {
		matched := false
		for s, j in sep {
			if strings.has_prefix(text[i:], s) {
				if i > lastmatch {
					if !first { fmt.print(", ") }
					first = false
					fmt.printf("'%s'", text[lastmatch:i])
				}
				if !first { fmt.print(", ") }
				first = false
				fmt.printf("(%d, %d)", j, i)
				i += len(s)
				lastmatch = i
				matched = true
				break
			}
		}
		if !matched {
			i += 1
		}
	}
	if i > lastmatch {
		if !first { fmt.print(", ") }
		fmt.printf("'%s'", text[lastmatch:i])
	}
	fmt.println("]")
}

main :: proc() {
	multisplit("a!===b=!=c", {"==", "!=", "="})
	multisplit("a!===b=!=c", {"!=", "==", "="})
}
