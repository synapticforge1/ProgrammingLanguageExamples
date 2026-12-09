// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Globalization;

var cities = new List<City> {
    new("Lagos", 21.0), new("Cairo", 15.2), new("Kinshasa-Brazzaville", 11.3),
    new("Greater Johannesburg", 7.55), new("Mogadishu", 5.85), new("Khartoum-Omdurman", 4.98),
    new("Dar Es Salaam", 4.7), new("Alexandria", 4.58), new("Abidjan", 4.4), new("Casablanca", 3.98)
};
Console.WriteLine(cities.FindIndex(c => c.Name == "Dar Es Salaam"));
Console.WriteLine(cities.First(c => c.Population < 5).Name);
Console.WriteLine(cities.First(c => c.Name.StartsWith('A')).Population.ToString(CultureInfo.InvariantCulture));

record City(string Name, double Population);
