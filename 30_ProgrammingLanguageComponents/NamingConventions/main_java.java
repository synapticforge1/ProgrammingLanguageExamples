// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to print a listing. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;

public class Main {

	static void line(String kind, String rule) { System.out.println(kind + ": " + rule); }

	public static void main(String[] arguments) {
		SolarSystem solarSystem = new SolarSystem();
		System.out.println("Naming conventions: Java");
		line("module", "all-lower-case dotted package names (com.example.solar); one public class per file, named like the file");
		line("type", "UpperCamelCase for classes, interfaces and enums (SolarSystem, Planet)");
		line("function", "lowerCamelCase method names (showSunDiameter, listPlanets)");
		line("variable", "lowerCamelCase (solarSystem, arguments)");
		line("constant", "UPPER_SNAKE_CASE for static final fields and enum values (SOLAR_DIAMETER, MERCURY)");
		line("private", "no prefix or suffix; the private keyword does the work (planets)");
		solarSystem.showSunDiameter();
		System.out.println("use: The planetary system comprises of:");
		solarSystem.listPlanets();
	}

}

enum Planet { MERCURY, VENUS, EARTH, MARS, JUPITER, SATURN, URANUS, NEPTUNE, PLUTO }

class SolarSystem {

	public SolarSystem() {
		for ( Planet planet : Planet.values() ) {
			planets.add(planet);
		}
	}

	 public void showSunDiameter() {
		 System.out.println("use: The diameter of the sun is approximately " + SOLAR_DIAMETER + " km");
	 }

	public void listPlanets() {
		System.out.println(planets);
	}

    private List<Planet> planets = new ArrayList<Planet>();

    private static final int SOLAR_DIAMETER = 1_390_000;

}
