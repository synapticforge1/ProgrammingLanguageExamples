// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Element :: struct {
	name:       string,
	population: f64,
}

list := [?]Element{
	{"Lagos", 21},
	{"Cairo", 15.2},
	{"Kinshasa-Brazzaville", 11.3},
	{"Greater Johannesburg", 7.55},
	{"Mogadishu", 5.85},
	{"Khartoum-Omdurman", 4.98},
	{"Dar Es Salaam", 4.7},
	{"Alexandria", 4.58},
	{"Abidjan", 4.4},
	{"Casablanca", 3.98},
}

find :: proc(cond: proc(e: ^Element) -> bool) -> int {
	for i in 0 ..< len(list) {
		if cond(&list[i]) {
			return i
		}
	}
	return -1
}

main :: proc() {
	fmt.println(find(proc(e: ^Element) -> bool {
		return e.name == "Dar Es Salaam"
	}))

	i := find(proc(e: ^Element) -> bool {
		return e.population < 5
	})
	if i < 0 {
		fmt.println("*** not found ***")
	} else {
		fmt.println(list[i].name)
	}

	i = find(proc(e: ^Element) -> bool {
		return strings.has_prefix(e.name, "A")
	})
	if i < 0 {
		fmt.println("*** not found ***")
	} else {
		fmt.println(list[i].population)
	}
}
