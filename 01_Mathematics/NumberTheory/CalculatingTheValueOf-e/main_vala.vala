// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// 14 significant digits (D74): %.14g rounds an exact tie to the even digit and drops trailing zeros
string fmt (double x) {
    return "%.14g".printf (x);
}

void main () {
    // Brother's formula
    double e0 = 0;
    double e = 2;
    int n = 0;
    double fact = 1;
    while (e - e0 > 1e-15) {
        e0 = e;
        n += 1;
        fact *= 2.0 * n * (2.0 * n + 1);
        e += (2.0 * n + 2) / fact;
    }
    print ("Computed e = %s\n", fmt (e));
    print ("Real e = %s\n", fmt (GLib.Math.E));
}
