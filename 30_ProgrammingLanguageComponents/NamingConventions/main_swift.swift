// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_java.java (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let solarDiameter = 1390000

enum Planet: String {
    case mercury, venus, earth, mars
}

struct SolarSystem {
    private let planets: [Planet] = [.mercury, .venus, .earth, .mars]

    var planetCount: Int { planets.count }

    func showSunDiameter() {
        print("use: The diameter of the sun is approximately \(solarDiameter) km")
    }
}

func line(_ kind: String, _ rule: String) { print("\(kind): \(rule)") }

let solarSystem = SolarSystem()
print("Naming conventions: Swift")
line("module", "UpperCamelCase module and framework names (Foundation, SolarSystem)")
line("type", "UpperCamelCase (SolarSystem, Planet)")
line("function", "lowerCamelCase, read as a phrase at the call site (showSunDiameter)")
line("variable", "lowerCamelCase (solarSystem, planetCount)")
line("constant", "lowerCamelCase, not ALL_CAPS (solarDiameter); enum cases lowerCamelCase (earth)")
line("private", "the private keyword, no prefix (planets); an underscore prefix marks an internal API")
print("use: \(solarSystem.planetCount) planets, home is \(Planet.earth.rawValue)")
solarSystem.showSunDiameter()
