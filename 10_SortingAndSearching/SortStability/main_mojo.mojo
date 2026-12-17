# Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's builtin sort() is unstable by default, but Python's sorted() is stable and the output relies on ties
# keeping their original order, so this program uses sort[stable=True](xs, cmp_fn=f).


@fieldwise_init
struct Pair(Copyable, Movable):
    var country: String
    var city: String


def by_city(a: Pair, b: Pair) -> Bool:
    return a.city < b.city


def by_country(a: Pair, b: Pair) -> Bool:
    return a.country < b.country


def show(xs: List[Pair]):
    for x in xs:
        print(x.country, x.city)


def main() raises:
    var country_city: List[Pair] = [
        Pair("UK", "London"),
        Pair("US", "New York"),
        Pair("US", "Birmingham"),
        Pair("UK", "Birmingham"),
    ]

    var city_sorted = country_city.copy()
    sort[stable=True](city_sorted, cmp_fn=by_city)
    var country_sorted = country_city.copy()
    sort[stable=True](country_sorted, cmp_fn=by_country)

    print("Original:")
    show(country_city)
    print("\nWhen sorted by city:")
    show(city_sorted)
    print("\nWhen sorted by country:")
    show(country_sorted)
