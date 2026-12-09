# Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# sort-by is stable
def show [title: string, rows: list] {
    print $title
    for r in $rows { print $"($r.country) ($r.city)" }
}

let country_city = [
    {country: "UK", city: "London"}
    {country: "US", city: "New York"}
    {country: "US", city: "Birmingham"}
    {country: "UK", city: "Birmingham"}
]

show "Original:" $country_city
print ""
show "When sorted by city:" ($country_city | sort-by city)
print ""
show "When sorted by country:" ($country_city | sort-by country)
