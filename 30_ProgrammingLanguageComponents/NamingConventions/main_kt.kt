// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to print a listing. See ATTRIBUTION.md.
const val SOLAR_DIAMETER = 864938

enum class Planet { MERCURY, VENUS, EARTH, MARS, JUPITER, SATURN, URANUS, NEPTUNE, PLUTO } // Yeah, Pluto!

class Star(val name: String) {
    fun showDiameter() {
        println("use: The diameter of the $name is ${"%,d".format(SOLAR_DIAMETER)} miles")
    }
}

class SolarSystem(val star: Star) {
    private val planets = mutableListOf<Planet>()  // some people might prefer _planets

    init {
       for (planet in Planet.values()) planets.add(planet)
    }

    fun listPlanets() {
       println(planets)
    }
}

fun line(kind: String, rule: String) = println("$kind: $rule")

fun main() {
    val sun = Star("sun")
    val ss = SolarSystem(sun)
    println("Naming conventions: Kotlin")
    line("module", "lower-case dotted package names (com.example.solar); a file named after its main class (SolarSystem.kt)")
    line("type", "UpperCamelCase (Star, SolarSystem, Planet)")
    line("function", "lowerCamelCase (showDiameter, listPlanets)")
    line("variable", "lowerCamelCase (sun, ss)")
    line("constant", "UPPER_SNAKE_CASE for const val and enum entries (SOLAR_DIAMETER, MERCURY)")
    line("private", "no prefix; a backing property may use a leading underscore (planets, _planets)")
    sun.showDiameter()
    println("use: Its planetary system comprises :")
    ss.listPlanets()
}
