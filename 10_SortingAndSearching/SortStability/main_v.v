// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Rec {
	country string
	city    string
}

// stable insertion sort: only moves an element past strictly greater ones
fn stable_sort(rows []Rec, by_city bool) []Rec {
	mut a := rows.clone()
	for i in 1 .. a.len {
		key := a[i]
		mut j := i - 1
		for j >= 0 && (if by_city { a[j].city > key.city } else { a[j].country > key.country }) {
			a[j + 1] = a[j]
			j--
		}
		a[j + 1] = key
	}
	return a
}

fn show(title string, rows []Rec) {
	println(title)
	for r in rows {
		println('${r.country} ${r.city}')
	}
}

fn main() {
	country_city := [
		Rec{'UK', 'London'},
		Rec{'US', 'New York'},
		Rec{'US', 'Birmingham'},
		Rec{'UK', 'Birmingham'},
	]
	show('Original:', country_city)
	println('')
	show('When sorted by city:', stable_sort(country_city, true))
	println('')
	show('When sorted by country:', stable_sort(country_city, false))
}
