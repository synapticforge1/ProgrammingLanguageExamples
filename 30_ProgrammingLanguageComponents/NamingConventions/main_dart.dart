// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Library file names are lowercase_with_underscores; Effective Dart is enforced by the dart analyzer's linter.
const solarDiameter = 1390000;

enum Planet { mercury, venus, earth, mars }

class SolarSystem {
  final List<Planet> _planets = Planet.values.toList();

  int get planetCount => _planets.length;

  void showSunDiameter() {
    print('use: The diameter of the sun is approximately $solarDiameter km');
  }
}

void line(String kind, String rule) => print('$kind: $rule');

void main() {
  final solarSystem = SolarSystem();
  print('Naming conventions: Dart');
  line('module', 'lowercase_with_underscores for libraries and files (solar_system.dart)');
  line('type', 'UpperCamelCase (SolarSystem, Planet)');
  line('function', 'lowerCamelCase (showSunDiameter)');
  line('variable', 'lowerCamelCase (planetCount, solarSystem)');
  line('constant', 'lowerCamelCase (solarDiameter), enum values too (earth)');
  line('private', 'a leading underscore makes a name library-private (_planets)');
  print('use: ${solarSystem.planetCount} planets, home is ${Planet.earth.name}');
  solarSystem.showSunDiameter();
}
