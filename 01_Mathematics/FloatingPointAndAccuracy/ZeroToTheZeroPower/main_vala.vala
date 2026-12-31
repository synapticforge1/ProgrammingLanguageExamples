// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0.
// A float or int base uses a small integer-exponent pow (valac does not link libm, so Math.pow fails to link); a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
double int_pow (double b, int e) {
    double r = 1.0;
    for (int k = 0; k < e.abs (); k++) {
        r *= b;
    }
    return e < 0 ? 1.0 / r : r;
}

errordomain DecimalError {
    INVALID_OPERATION
}

string decimal_pow (double base_value, int exponent) throws DecimalError {
    if (base_value == 0.0 && exponent == 0) {
        throw new DecimalError.INVALID_OPERATION ("InvalidOperation");
    }
    return "0";
}

string pad_left (string s, int n) {
    return string.nfill (n > s.length ? n - s.length : 0, ' ') + s;
}

string pad_right (string s, int n) {
    return s + string.nfill (n > s.length ? n - s.length : 0, ' ');
}

void main () {
    string[] label = { "0", "0.0", "0", "0", "-0.0", "-0.0" };
    bool[] decimal = { false, false, true, false, false, true };
    double neg_zero = -1.0 * 0.0;
    double[] value = { 0.0, 0.0, 0.0, 0.0, neg_zero, neg_zero };
    for (int i = 0; i < 6; i++) {
        for (int j = 0; j < 6; j++) {
            string ans;
            if (decimal[i]) {
                try {
                    ans = decimal_pow (value[i], (int) value[j]);
                } catch (DecimalError e) {
                    ans = "<Exception raised>";
                }
            } else {
                ans = "%.1f".printf (int_pow (value[i], (int) value[j]));
            }
            print ("%s ** %s =   %s\n", pad_left (label[i], 5), pad_right (label[j], 5), ans);
        }
    }
}
