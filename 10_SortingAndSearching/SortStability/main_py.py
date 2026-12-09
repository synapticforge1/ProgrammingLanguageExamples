# Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    country_city = [
        ("UK", "London"),
        ("US", "New York"),
        ("US", "Birmingham"),
        ("UK", "Birmingham"),
    ]

    city_sorted = sorted(country_city, key=lambda k: k[1])
    country_sorted = sorted(country_city, key=lambda k: k[0])

    print("Original:")
    for x in country_city:
        print(f"{x[0]} {x[1]}")

    print("\nWhen sorted by city:")
    for x in city_sorted:
        print(f"{x[0]} {x[1]}")

    print("\nWhen sorted by country:")
    for x in country_sorted:
        print(f"{x[0]} {x[1]}")