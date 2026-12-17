// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

SOLAR_DIAMETER :: 1390000

Planet :: enum {
	Mercury,
	Venus,
	Earth,
	Mars,
}

Solar_System :: struct {
	planets: [4]Planet,
}

planet_count :: proc(s: Solar_System) -> int {
	return len(s.planets)
}

show_sun_diameter :: proc() {
	fmt.printfln("use: The diameter of the sun is approximately %d km", SOLAR_DIAMETER)
}

line :: proc(kind, rule: string) {
	fmt.printfln("%s: %s", kind, rule)
}

main :: proc() {
	solar_system := Solar_System{planets = {.Mercury, .Venus, .Earth, .Mars}}
	fmt.println("Naming conventions: Odin")
	line("module", "lower_snake_case package names (main); the package name is the directory name")
	line("type", "Ada_Case types (Solar_System) or plain Pascal (Planet); the core library uses both")
	line("function", "snake_case procedures (show_sun_diameter, planet_count)")
	line("variable", "snake_case (solar_system)")
	line("constant", "UPPER_SNAKE_CASE or snake_case compile-time constants (SOLAR_DIAMETER); the style is not enforced")
	line("private", "the @(private) attribute marks a declaration file-private; no prefix")
	fmt.printfln("use: %d planets, home is %v", planet_count(solar_system), solar_system.planets[2])
	show_sun_diameter()
}
