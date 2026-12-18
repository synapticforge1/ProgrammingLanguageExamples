# Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no access control, so a leading underscore (_planets) is only a convention, as in Python; there is no
# name mangling. The rules shown follow the Mojo stdlib style guide (mojolang.org, "Coding standards & style guide");
# it does not cover module or private names, so those lines describe what the stdlib does. Nothing enforces them.
comptime solar_diameter = 1390000


struct Planet(Copyable, Movable):
    var name: String

    def __init__(out self, name: String):
        self.name = name


struct SolarSystem:
    var _planets: List[Planet]

    def __init__(out self):
        self._planets = List[Planet]()
        var names: List[String] = ["Mercury", "Venus", "Earth", "Mars"]
        for n in names:
            self._planets.append(Planet(n))

    def planet_count(self) -> Int:
        return len(self._planets)

    def home_name(self) -> String:
        return self._planets[2].name

    def show_sun_diameter(self):
        print("use: The diameter of the sun is approximately", solar_diameter, "km")


def line(kind: String, rule: String):
    print(kind + ": " + rule)


def main():
    var solar_system = SolarSystem()
    print("Naming conventions: Mojo")
    line("module", "lowercase module and package names, as in the stdlib (std.collections, std.time)")
    line("type", "PascalCase for structs, traits and type parameters (SolarSystem, Planet, Copyable, T)")
    line("function", "snake_case for def functions and methods (show_sun_diameter, planet_count)")
    line("variable", "snake_case (solar_system)")
    line("constant", "snake_case for a comptime value (solar_diameter); PascalCase for a comptime type alias")
    line("private", "a leading _ marks internal names (_planets), as in the stdlib: nothing is enforced or mangled; __dunder__ methods (__init__) belong to the language")
    print("use:", solar_system.planet_count(), "planets, home is", solar_system.home_name())
    solar_system.show_sun_diameter()
