// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Adapted from the Rosetta Code V (Vlang) solution (GFDL 1.3), updated for V 0.5 (map iteration order is not the insertion order, so the map became an array of records). See ATTRIBUTION.md.
struct City {
	name       string
	population f64
}

const cities = [City{'Lagos', 21.0}, City{'Cairo', 15.2}, City{'Kinshasa-Brazzaville', 11.3},
	City{'Greater Johannesburg', 7.55}, City{'Mogadishu', 5.85}, City{'Khartoum-Omdurman', 4.98},
	City{'Dar Es Salaam', 4.7}, City{'Alexandria', 4.58}, City{'Abidjan', 4.4}, City{'Casablanca', 3.98}]

fn main() {
	mut count := 0
	mut r1 := ''
	mut r2 := ''
	mut r3 := ''
	mut found_index := false
	mut found_pop := false
	mut found_a := false
	for c in cities {
		city := c.name
		population := c.population
		count++
		if city == 'Dar Es Salaam' && !found_index {
			found_index = true
			r1 = '${count - 1}'
		}
		if population < 5 && !found_pop {
			found_pop = true
			r2 = city
		}
		if city[0].ascii_str() == 'A' && !found_a {
			found_a = true
			r3 = '${population}'
		}
	}
	println([r1, r2, r3].join('\n'))
}
