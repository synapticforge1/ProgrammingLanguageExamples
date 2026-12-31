// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Transliterated from main_kt.kt (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string tf (bool b) {
    return b ? "true" : "false";
}

void show (double x) {
    print ("%s\n", tf (x.is_infinity () != 0));
    print ("%s\n", tf (!(x.is_infinity () != 0) && !x.is_nan ()));
    print ("%s %s\n", tf (x < 0), tf (x > 0));
}

void main () {
    double p = double.INFINITY;       // +∞
    show (p);
    show (-p);                         // -∞
}
