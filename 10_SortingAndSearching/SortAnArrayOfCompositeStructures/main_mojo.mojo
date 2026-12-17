# Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no format spec, so the name is padded to 6 columns by hand.


@fieldwise_init
struct Person(Copyable, Movable):
    var name: String
    var category: String


def by_name(a: Person, b: Person) -> Bool:
    return a.name < b.name


def main():
    var people: List[Person] = [
        Person("David", "Manager"),
        Person("Alice", "Sales"),
        Person("Joanna", "Director"),
        Person("Henry", "Admin"),
        Person("Tim", "Sales"),
        Person("Juan", "Admin"),
    ]
    sort(people, cmp_fn=by_name)
    for p in people:
        var pad = String("")
        for _ in range(6 - p.name.byte_length()):
            pad += " "
        print(p.name + pad, ":", p.category)
