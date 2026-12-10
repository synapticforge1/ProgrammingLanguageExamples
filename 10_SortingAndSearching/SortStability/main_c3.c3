// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// The sort is not assumed stable, so each record carries its original position
// and the comparators break ties with it, which makes the sort stable.
struct CountryCity
{
    String country;
    String city;
    int pos;
}

fn int compare_by_city(CountryCity a, CountryCity b)
{
    int c = a.city.compare_to(b.city);
    return c != 0 ? c : a.pos - b.pos;
}

fn int compare_by_country(CountryCity a, CountryCity b)
{
    int c = a.country.compare_to(b.country);
    return c != 0 ? c : a.pos - b.pos;
}

fn void sort(CountryCity[] items, bool by_city)
{
    for (usz i = 1; i < items.len; i++)
    {
        CountryCity key = items[i];
        int j = (int)i - 1;
        while (j >= 0)
        {
            int c = by_city ? compare_by_city(items[j], key) : compare_by_country(items[j], key);
            if (c <= 0) break;
            items[j + 1] = items[j];
            j--;
        }
        items[j + 1] = key;
    }
}

fn void show(CountryCity[] items)
{
    foreach (it : items) io::printfn("%s %s", it.country, it.city);
}

fn int main()
{
    CountryCity[4] country_city = {
        { "UK", "London", 0 },
        { "US", "New York", 1 },
        { "US", "Birmingham", 2 },
        { "UK", "Birmingham", 3 },
    };
    CountryCity[4] city_sorted = country_city;
    CountryCity[4] country_sorted = country_city;
    sort(&city_sorted, true);
    sort(&country_sorted, false);

    io::printn("Original:");
    show(&country_city);
    io::printn("\nWhen sorted by city:");
    show(&city_sorted);
    io::printn("\nWhen sorted by country:");
    show(&country_sorted);
    return 0;
}
