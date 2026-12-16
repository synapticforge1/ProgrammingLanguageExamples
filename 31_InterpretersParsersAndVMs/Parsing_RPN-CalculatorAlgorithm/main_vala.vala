// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib only. Python's float repr: every value here has at most 13 decimals and is exact, so the text is
// "%.13f" with the trailing zeros trimmed (and ".0" kept on whole numbers).
string repr(double v) {
    string s = "%.13f".printf(v);
    int end = s.length;
    while (s[end - 1] == '0') end--;
    if (s[end - 1] == '.') end++;
    return s.substring(0, end);
}

// valac is run without -lm, so pow() does not link: x ^ n for a whole number n is repeated multiplication.
double power(double b, double n) {
    int k = (int) n.abs();
    double r = 1.0;
    for (int i = 0; i < k; i++) r *= b;
    return n < 0 ? 1.0 / r : r;
}

double apply(string op, double x, double y) {
    switch (op) {
    case "+": return y + x;
    case "-": return y - x;
    case "*": return y * x;
    case "/": return y / x;
    default: return power(y, x);
    }
}

void main() {
    double[] a = {};
    foreach (unowned string c in "3 4 2 * 1 5 - 2 3 ^ ^ / +".split(" ")) {
        if (c in new string[] { "+", "-", "*", "/", "^" }) {
            double x = a[a.length - 1];
            double y = a[a.length - 2];
            a.resize(a.length - 2);
            a += apply(c, x, y);
        } else {
            a += double.parse(c);
        }
        string[] parts = {};
        foreach (double v in a) parts += repr(v);
        print("%s [%s]\n", c, string.joinv(", ", parts));
    }
}
