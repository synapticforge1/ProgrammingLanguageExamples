// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

// LINQ OrderBy is a stable sort (Array.Sort is not)
var countryCity = new[] {
    (Country: "UK", City: "London"),
    (Country: "US", City: "New York"),
    (Country: "US", City: "Birmingham"),
    (Country: "UK", City: "Birmingham"),
};
var citySorted = countryCity.OrderBy(r => r.City, StringComparer.Ordinal).ToArray();
var countrySorted = countryCity.OrderBy(r => r.Country, StringComparer.Ordinal).ToArray();

Show("Original:", countryCity);
Console.WriteLine();
Show("When sorted by city:", citySorted);
Console.WriteLine();
Show("When sorted by country:", countrySorted);

static void Show(string title, (string Country, string City)[] rows)
{
    Console.WriteLine(title);
    foreach (var r in rows) Console.WriteLine($"{r.Country} {r.City}");
}
