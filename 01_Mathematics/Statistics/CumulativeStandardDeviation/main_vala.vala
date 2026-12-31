// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A stateful class that takes one number at a time.
// Note (Vala 0.56): the compiler rejects a class name shorter than three characters, so the SD of main_py.py is StdDev here.
class StdDev : Object {
    double sum = 0.0;
    double sum2 = 0.0;
    double n = 0.0;

    public double calculate (double x) {
        sum += x;
        sum2 += x * x;
        n += 1.0;
        return Math.sqrt (sum2 / n - (sum * sum) / (n * n));
    }
}

// 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

void main () {
    var sd = new StdDev ();
    int[] values = { 2, 4, 4, 4, 5, 5, 7, 9 };
    foreach (int value in values) {
        double result = sd.calculate (value);
        print ("%d, %s\n", value, fmt (result));
    }
}
