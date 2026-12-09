// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_rs.rs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string[] names = {"David", "Alice", "Joanna", "Henry", "Tim", "Juan"};
    string[] cats = {"Manager", "Sales", "Director", "Admin", "Sales", "Admin"};
    // insertion sort by name, moving both arrays together (no libgee available)
    for (int i = 1; i < names.length; i++) {
        string kn = names[i];
        string kc = cats[i];
        int j = i - 1;
        while (j >= 0 && strcmp(names[j], kn) > 0) {
            names[j + 1] = names[j];
            cats[j + 1] = cats[j];
            j--;
        }
        names[j + 1] = kn;
        cats[j + 1] = kc;
    }
    for (int i = 0; i < names.length; i++)
        print("%-6s : %s\n", names[i], cats[i]);
}
