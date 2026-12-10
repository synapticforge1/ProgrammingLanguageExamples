// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_cpp.cpp (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.algorithm : sort, SwapStrategy;

struct CountryCity
{
    string country;
    string city;
}

void show(const CountryCity[] items)
{
    foreach (it; items)
        writeln(it.country, " ", it.city);
}

void main()
{
    auto countryCity = [
        CountryCity("UK", "London"),
        CountryCity("US", "New York"),
        CountryCity("US", "Birmingham"),
        CountryCity("UK", "Birmingham"),
    ];

    // SwapStrategy.stable keeps equal elements in their original order.
    auto citySorted = countryCity.dup;
    citySorted.sort!((a, b) => a.city < b.city, SwapStrategy.stable);
    auto countrySorted = countryCity.dup;
    countrySorted.sort!((a, b) => a.country < b.country, SwapStrategy.stable);

    writeln("Original:");
    show(countryCity);
    writeln("\nWhen sorted by city:");
    show(citySorted);
    writeln("\nWhen sorted by country:");
    show(countrySorted);
}
