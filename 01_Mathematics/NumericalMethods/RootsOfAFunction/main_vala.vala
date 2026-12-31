// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
double f (double x) {
    return x * x * x - 3.0 * x * x + 2.0 * x;
}

void main () {
    double step = 1.0e-3;
    double x = -1.0;
    bool s = f (x) > 0.0;

    while (x <= 3.0) {
        double value = f (x);
        if (value == 0.0)
            print ("Root found at %e\n", x);
        else if ((value > 0.0) != s)
            print ("Root found near %e\n", x);
        s = value > 0.0;
        x += step;
    }
}
