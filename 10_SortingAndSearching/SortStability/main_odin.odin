// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// The sort is not assumed stable, so each record carries its original position
// and the comparators break ties with it, which makes the sort stable.
CountryCity :: struct {
	country: string,
	city:    string,
	pos:     int,
}

compare_by_city :: proc(a, b: CountryCity) -> int {
	c := strings.compare(a.city, b.city)
	return c != 0 ? c : a.pos - b.pos
}

compare_by_country :: proc(a, b: CountryCity) -> int {
	c := strings.compare(a.country, b.country)
	return c != 0 ? c : a.pos - b.pos
}

sort_records :: proc(items: []CountryCity, by_city: bool) {
	for i in 1 ..< len(items) {
		key := items[i]
		j := i - 1
		for j >= 0 {
			c := compare_by_city(items[j], key) if by_city else compare_by_country(items[j], key)
			if c <= 0 {break}
			items[j + 1] = items[j]
			j -= 1
		}
		items[j + 1] = key
	}
}

show :: proc(items: []CountryCity) {
	for it in items {
		fmt.printfln("%s %s", it.country, it.city)
	}
}

main :: proc() {
	country_city := [4]CountryCity{
		{"UK", "London", 0},
		{"US", "New York", 1},
		{"US", "Birmingham", 2},
		{"UK", "Birmingham", 3},
	}
	city_sorted := country_city
	country_sorted := country_city
	sort_records(city_sorted[:], true)
	sort_records(country_sorted[:], false)

	fmt.println("Original:")
	show(country_city[:])
	fmt.println("\nWhen sorted by city:")
	show(city_sorted[:])
	fmt.println("\nWhen sorted by country:")
	show(country_sorted[:])
}
