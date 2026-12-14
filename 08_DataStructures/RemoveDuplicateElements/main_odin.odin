// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Transliterated from main_rs.rs (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// An element is either an integer or a string (the shared data mixes both).
Item :: union {
	int,
	string,
}

main :: proc() {
	items := []Item{1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d"}

	unique: [dynamic]Item
	defer delete(unique)
	for x in items {
		seen := false
		for u in unique {
			if u == x {
				seen = true
				break
			}
		}
		if !seen {
			append(&unique, x)
		}
	}

	fmt.print("[")
	for u, i in unique {
		if i > 0 {
			fmt.print(", ")
		}
		switch v in u {
		case int:
			fmt.print(v)
		case string:
			fmt.printf("'%s'", v)
		}
	}
	fmt.println("]")
}
