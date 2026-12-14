// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Triple :: struct {
	gold, silver, bronze: int,
}

main :: proc() {
	// make an empty map
	olympic_medals := make(map[string]Triple)
	defer delete(olympic_medals)

	// set values
	olympic_medals["United States"] = Triple{1072, 859, 749}
	olympic_medals["Soviet Union"] = Triple{473, 376, 355}
	olympic_medals["Great Britain"] = Triple{246, 276, 284}
	olympic_medals["Germany"] = Triple{252, 260, 270}

	// map iteration order is not specified, so print in the insertion order
	order := [?]string{"United States", "Soviet Union", "Great Britain", "Germany"}
	for country in order {
		t, ok := olympic_medals[country]
		if ok {
			fmt.printfln("%s: Triple(gold=%d, silver=%d, bronze=%d)", country, t.gold, t.silver, t.bronze)
		}
	}
}
