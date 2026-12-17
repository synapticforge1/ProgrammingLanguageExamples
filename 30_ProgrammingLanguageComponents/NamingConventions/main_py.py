# Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
# Transliterated from main_java.java (Rosetta Code has no Python solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
SOLAR_DIAMETER = 1390000


class Planet:
    def __init__(self, name):
        self.name = name


class SolarSystem:
    def __init__(self):
        self._planets = [Planet(n) for n in ("Mercury", "Venus", "Earth", "Mars")]
        self.__secret = 42  # name-mangled to _SolarSystem__secret

    def planet_count(self):
        return len(self._planets)

    def show_sun_diameter(self):
        print(f"use: The diameter of the sun is approximately {SOLAR_DIAMETER} km")


def line(kind, rule):
    print(f"{kind}: {rule}")


solar_system = SolarSystem()
print("Naming conventions: Python")
line("module", "short lower_snake_case module names (solar_system.py), PEP 8")
line("type", "CapWords classes (SolarSystem, Planet)")
line("function", "lower_snake_case (show_sun_diameter, planet_count)")
line("variable", "lower_snake_case (solar_system)")
line("constant", "UPPER_SNAKE_CASE module level (SOLAR_DIAMETER); only a convention")
line("private", "one leading underscore means internal (_planets); two mangle the name (__secret); __dunder__ names belong to the language")
print(f"use: {solar_system.planet_count()} planets, home is {solar_system._planets[2].name}")
solar_system.show_sun_diameter()
