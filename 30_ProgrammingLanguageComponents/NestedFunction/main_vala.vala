// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_cs.cs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string make_list (string separator) {
    int counter = 1;

    string make_item (string item) {
        var result = "%d%s%s\n".printf (counter, separator, item);
        counter += 1;
        return result;
    }

    return make_item ("first") + make_item ("second") + make_item ("third");
}

void main () {
    print ("%s", make_list (". "));
}
