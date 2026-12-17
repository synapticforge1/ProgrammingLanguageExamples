// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main

const solar_diameter = 1390000

enum Planet {
	mercury
	venus
	earth
	mars
}

struct SolarSystem {
	planets []Planet // private by default, no prefix
}

fn (s SolarSystem) show_sun_diameter() {
	println('use: The diameter of the sun is approximately ${solar_diameter} km')
}

fn line(kind string, rule string) {
	println('${kind}: ${rule}')
}

fn main() {
	solar_system := SolarSystem{
		planets: [Planet.mercury, Planet.venus, Planet.earth, Planet.mars]
	}
	println('Naming conventions: V')
	line('module', 'short lower_snake_case module names (main)')
	line('type', 'PascalCase structs, enums and interfaces (SolarSystem, Planet); the compiler enforces it')
	line('function', 'snake_case functions and methods (show_sun_diameter); the compiler enforces it')
	line('variable', 'snake_case (solar_system); no camelCase, no capitals')
	line('constant', 'snake_case, no ALL_CAPS (solar_diameter); enum values snake_case (earth)')
	line('private', 'fields and functions are private unless marked pub (planets); v fmt reformats the source')
	println('use: ${solar_system.planets.len} planets, home is ${Planet.earth}')
	solar_system.show_sun_diameter()
}
