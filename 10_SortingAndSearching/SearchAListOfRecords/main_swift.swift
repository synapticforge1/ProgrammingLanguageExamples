// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Place {
  var name: String
  var population: Double
}

let places = [
  Place(name: "Lagos", population: 21.0),
  Place(name: "Cairo", population: 15.2),
  Place(name: "Kinshasa-Brazzaville", population: 11.3),
  Place(name: "Greater Johannesburg", population: 7.55),
  Place(name: "Mogadishu", population: 5.85),
  Place(name: "Khartoum-Omdurman", population: 4.98),
  Place(name: "Dar Es Salaam", population: 4.7),
  Place(name: "Alexandria", population: 4.58),
  Place(name: "Abidjan", population: 4.4),
  Place(name: "Casablanca", population: 3.98)
]

guard let salaamI = places.firstIndex(where: { $0.name == "Dar Es Salaam" }) else {
  fatalError()
}

print(salaamI)

guard let lessThan5 = places.first(where: { $0.population < 5 }) else {
  fatalError()
}

print(lessThan5.name)

guard let startsWithA = places.first(where: { $0.name.hasPrefix("A") }) else {
  fatalError()
}

print(startsWithA.population)
