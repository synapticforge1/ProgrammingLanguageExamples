// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Records are kept as parallel arrays; a stable insertion sort orders an index permutation.

// stable insertion sort: only moves an element past strictly greater ones
int[] stable_order(string[] countries, string[] cities, bool by_city) {
    int[] order = { 0, 1, 2, 3 };
    for (int i = 1; i < order.length; i++) {
        int key = order[i];
        int j = i - 1;
        while (j >= 0 && (by_city ? strcmp(cities[order[j]], cities[key]) > 0
                                  : strcmp(countries[order[j]], countries[key]) > 0)) {
            order[j + 1] = order[j];
            j--;
        }
        order[j + 1] = key;
    }
    return order;
}

void show(string[] countries, string[] cities, string title, int[] order) {
    print("%s\n", title);
    foreach (int i in order)
        print("%s %s\n", countries[i], cities[i]);
}

void main() {
    string[] countries = { "UK", "US", "US", "UK" };
    string[] cities = { "London", "New York", "Birmingham", "Birmingham" };
    show(countries, cities, "Original:", { 0, 1, 2, 3 });
    print("\n");
    show(countries, cities, "When sorted by city:", stable_order(countries, cities, true));
    print("\n");
    show(countries, cities, "When sorted by country:", stable_order(countries, cities, false));
}
