# Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SOLAR_DIAMETER = 1390000

def planet-count [planets: list<string>] { $planets | length }

def show-sun-diameter [] {
    print $"use: The diameter of the sun is approximately ($SOLAR_DIAMETER) km"
}

def line [kind: string, rule: string] { print $"($kind): ($rule)" }

let planets = [Mercury Venus Earth Mars]
print "Naming conventions: Nu"
line "module" "kebab-case module and file names (solar-system.nu); a module exports with 'export'"
line "type" "Nu has no user-defined types; built-in type names are lower case (list, record, int)"
line "function" "kebab-case commands (planet-count, show-sun-diameter), as in the built-ins (str join)"
line "variable" "snake_case variables (solar_system); loop and flag names are short"
line "constant" "snake_case or UPPER_SNAKE_CASE after const (SOLAR_DIAMETER)"
line "private" "a def without export stays private to its module (planet-count)"
print $"use: (planet-count $planets) planets, home is ($planets | get 2)"
show-sun-diameter
