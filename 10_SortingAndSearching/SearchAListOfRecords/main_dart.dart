// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class City {
  final String name;
  final double population;
  City(this.name, this.population);
}

void main() {
  final cities = [
    City("Lagos", 21.0), City("Cairo", 15.2), City("Kinshasa-Brazzaville", 11.3),
    City("Greater Johannesburg", 7.55), City("Mogadishu", 5.85), City("Khartoum-Omdurman", 4.98),
    City("Dar Es Salaam", 4.7), City("Alexandria", 4.58), City("Abidjan", 4.4), City("Casablanca", 3.98),
  ];
  print(cities.indexWhere((c) => c.name == "Dar Es Salaam"));
  print(cities.firstWhere((c) => c.population < 5).name);
  print(cities.firstWhere((c) => c.name.startsWith("A")).population);
}
