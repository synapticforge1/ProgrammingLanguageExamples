// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
)

type CountryCity struct {
	country, city string
}

func show(title string, rows []CountryCity) {
	fmt.Println(title)
	for _, r := range rows {
		fmt.Println(r.country, r.city)
	}
}

func main() {
	countryCity := []CountryCity{
		{"UK", "London"},
		{"US", "New York"},
		{"US", "Birmingham"},
		{"UK", "Birmingham"},
	}

	// sort.SliceStable is stable; sort.Slice is not guaranteed to be
	citySorted := append([]CountryCity(nil), countryCity...)
	sort.SliceStable(citySorted, func(i, j int) bool { return citySorted[i].city < citySorted[j].city })
	countrySorted := append([]CountryCity(nil), countryCity...)
	sort.SliceStable(countrySorted, func(i, j int) bool { return countrySorted[i].country < countrySorted[j].country })

	show("Original:", countryCity)
	fmt.Println()
	show("When sorted by city:", citySorted)
	fmt.Println()
	show("When sorted by country:", countrySorted)
}
