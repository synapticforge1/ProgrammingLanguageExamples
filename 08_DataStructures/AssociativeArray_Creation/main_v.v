// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Triple {
	gold   int
	silver int
	bronze int
}

fn main() {
	// make empty map
	mut olympic_medals := map[string]Triple{}

	// set values
	olympic_medals['United States'] = Triple{1072, 859, 749}
	olympic_medals['Soviet Union'] = Triple{473, 376, 355}
	olympic_medals['Great Britain'] = Triple{246, 276, 284}
	olympic_medals['Germany'] = Triple{252, 260, 270}

	// V maps keep insertion order
	for country, t in olympic_medals {
		println('${country}: Triple(gold=${t.gold}, silver=${t.silver}, bronze=${t.bronze})')
	}
}
