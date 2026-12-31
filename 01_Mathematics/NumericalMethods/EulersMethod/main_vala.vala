// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
delegate double Deriv (double t, double y);

void euler (Deriv f, double y0, double a, double b, double h) {
    double t = a;
    double y = y0;
    while (t <= b) {
        print ("%6.3f %6.3f\n", t, y);
        t += h;
        y += h * f (t, y);
    }
}

double newtoncooling (double time, double temp) {
    return -0.07 * (temp - 20);
}

void main () {
    euler (newtoncooling, 100, 0, 100, 10);
}
