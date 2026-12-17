// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala functions can take C-style varargs (va_list, read until null); a runtime string[] is passed to a second function.
void print_all(string first, ...) {
    var l = va_list();
    print("%s\n", first);
    while (true) {
        string? s = l.arg();
        if (s == null) break;
        print("%s\n", s);
    }
}

void print_array(string[] things) {
    foreach (var x in things)
        print("%s\n", x);
}

void main() {
    print_all("Mary", "had", "a", "little", "lamb", null);
    string[] args = { "Rosetta", "Code", "Is", "Awesome!" };
    print_array(args);
}
