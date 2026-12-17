// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala follows GNOME naming: its C output turns SolarSystem.show_sun_diameter into solar_system_show_sun_diameter.
const int SOLAR_DIAMETER = 1390000;

enum Planet {
	MERCURY,
	VENUS,
	EARTH,
	MARS
}

class SolarSystem : Object {
	private Planet[] planets = { Planet.MERCURY, Planet.VENUS, Planet.EARTH, Planet.MARS };

	public int planet_count() {
		return planets.length;
	}

	public void show_sun_diameter() {
		print("use: The diameter of the sun is approximately %d km\n", SOLAR_DIAMETER);
	}
}

void line(string kind, string rule) {
	print("%s: %s\n", kind, rule);
}

void main() {
	var solar_system = new SolarSystem();
	print("Naming conventions: Vala\n");
	line("module", "UpperCamelCase namespaces (GLib); files lower_snake_case (solar_system.vala)");
	line("type", "UpperCamelCase classes, structs and enums (SolarSystem, Planet)");
	line("function", "lower_snake_case methods (show_sun_diameter, planet_count)");
	line("variable", "lower_snake_case (solar_system)");
	line("constant", "UPPER_SNAKE_CASE constants and enum values (SOLAR_DIAMETER, EARTH)");
	line("private", "the private keyword, no prefix (planets); a C name is namespace plus snake_case");
	print("use: %d planets, home index is %d\n", solar_system.planet_count(), (int) Planet.EARTH);
	solar_system.show_sun_diameter();
}
