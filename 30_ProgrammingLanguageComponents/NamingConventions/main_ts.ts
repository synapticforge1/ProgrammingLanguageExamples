// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_java.java (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SOLAR_DIAMETER = 1390000;

// Note (Node 22): an enum needs node --experimental-transform-types; Bun runs it directly.
enum Planet { Mercury, Venus, Earth, Mars }

interface Printable { print(): void }

class SolarSystem implements Printable {
  private planets: Planet[] = [Planet.Mercury, Planet.Venus, Planet.Earth, Planet.Mars];
  #secret = 42; // a runtime-private field, also hidden from other code

  planetCount(): number { return this.planets.length; }

  showSunDiameter(): void {
    console.log(`use: The diameter of the sun is approximately ${SOLAR_DIAMETER} km`);
  }

  print(): void { console.log(`use: secret is ${this.#secret}`); }
}

function line(kind: string, rule: string): void { console.log(`${kind}: ${rule}`); }

const solarSystem = new SolarSystem();
console.log("Naming conventions: TypeScript");
line("module", "kebab-case or camelCase file names (solar-system.ts); ES module imports by path");
line("type", "PascalCase classes, interfaces, enums and type aliases (SolarSystem, Printable, Planet); no I prefix in the official style");
line("function", "camelCase (showSunDiameter, planetCount)");
line("variable", "camelCase (solarSystem)");
line("constant", "UPPER_SNAKE_CASE for true constants (SOLAR_DIAMETER); enum members PascalCase (Earth)");
line("private", "the private keyword or a #field, historically an underscore prefix (planets, #secret)");
console.log(`use: ${solarSystem.planetCount()} planets, home is ${Planet[Planet.Earth]}`);
solarSystem.showSunDiameter();
solarSystem.print();
