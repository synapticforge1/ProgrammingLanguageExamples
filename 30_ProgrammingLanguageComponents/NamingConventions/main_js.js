// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SOLAR_DIAMETER = 1390000;

class SolarSystem {
  #secret = 42; // private field, enforced by the language
  _planets = ["Mercury", "Venus", "Earth", "Mars"]; // underscore: private only by convention

  planetCount() { return this._planets.length; }

  showSunDiameter() {
    console.log(`use: The diameter of the sun is approximately ${SOLAR_DIAMETER} km`);
  }

  secret() { return this.#secret; }
}

function line(kind, rule) { console.log(`${kind}: ${rule}`); }

const solarSystem = new SolarSystem();
console.log("Naming conventions: JavaScript");
line("module", "lower-case or kebab-case file names (solar-system.js); npm package names are lower case");
line("type", "PascalCase classes and constructors (SolarSystem); built-ins follow it (Map, Promise)");
line("function", "camelCase (showSunDiameter, planetCount); older built-ins are lower case (parseInt)");
line("variable", "camelCase (solarSystem)");
line("constant", "UPPER_SNAKE_CASE for true constants (SOLAR_DIAMETER); const itself does not require it");
line("private", "a #field is private to the class; a leading underscore is only a hint (_planets)");
console.log(`use: ${solarSystem.planetCount()} planets, home is ${solarSystem._planets[2]}`);
solarSystem.showSunDiameter();
console.log(`use: secret is ${solarSystem.secret()}`);
