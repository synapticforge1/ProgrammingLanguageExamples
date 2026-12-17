// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SOLAR_DIAMETER: i32 = 1390000;

enum Planet { Mercury, Venus, Earth, Mars }

class SolarSystem {
  private planets: Array<Planet> = [Planet.Mercury, Planet.Venus, Planet.Earth, Planet.Mars];

  planetCount(): i32 { return this.planets.length; }

  showSunDiameter(): void {
    console.log("use: The diameter of the sun is approximately " + SOLAR_DIAMETER.toString() + " km");
  }
}

function line(kind: string, rule: string): void { console.log(kind + ": " + rule); }

const solarSystem = new SolarSystem();
console.log("Naming conventions: AssemblyScript");
line("module", "kebab-case or camelCase file names (solar-system.ts); ES module imports");
line("type", "PascalCase classes and enums (SolarSystem, Planet); numeric types are lower case (i32, f64)");
line("function", "camelCase (showSunDiameter, planetCount)");
line("variable", "camelCase (solarSystem)");
line("constant", "UPPER_SNAKE_CASE (SOLAR_DIAMETER); enum members PascalCase (Earth)");
line("private", "the private keyword, no prefix (planets)");
console.log("use: " + solarSystem.planetCount().toString() + " planets, home is Earth = " + (Planet.Earth as i32).toString());
solarSystem.showSunDiameter();
