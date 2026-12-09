// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_rs.rs (Rosetta Code has no V (Vlang) solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Employee {
	name     string
	category string
}

fn main() {
	mut employees := [
		Employee{'David', 'Manager'},
		Employee{'Alice', 'Sales'},
		Employee{'Joanna', 'Director'},
		Employee{'Henry', 'Admin'},
		Employee{'Tim', 'Sales'},
		Employee{'Juan', 'Admin'},
	]
	employees.sort(a.name < b.name)
	for e in employees {
		pad := ' '.repeat(6 - e.name.len)
		println('${e.name}${pad} : ${e.category}')
	}
}
