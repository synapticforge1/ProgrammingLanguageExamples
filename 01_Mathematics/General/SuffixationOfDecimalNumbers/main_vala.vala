// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// valac does not link libm here, so the suffix is found by comparing with base^(step*k) instead of floor(log).

const string[] SUFFIXES = { "", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol" };

// base^e as a double: 10^e is parsed from text (correctly rounded), 2^e is exact
double power(int radix, int e) {
    if (radix == 2) {
        double r = 1.0;
        for (int i = 0; i < e; i++) r *= 2.0;
        return r;
    }
    return double.parse("1e%d".printf(e));
}

// digits < 0: not given
string suffize(string input, int digits, int radix) {
    int exponent_distance = radix == 2 ? 10 : 3;
    string num = input.strip().replace(",", "");
    string sign = "";
    if (num.has_prefix("+") || num.has_prefix("-")) {
        sign = num.substring(0, 1);
        num = num.substring(1);
    }
    double value = double.parse(num).abs();

    int suffix_index = 0;
    if (radix == 10 && value >= 1e100) {
        suffix_index = 13;
        value /= 1e100;
    } else if (value > 1) {
        for (int k = 1; k <= 12; k++) {
            if (value >= power(radix, exponent_distance * k)) suffix_index = k;
        }
        value /= power(radix, exponent_distance * suffix_index);
    }

    string num_str;
    if (digits >= 0) {
        num_str = "%.*f".printf(digits, value);
    } else {
        num_str = "%.3f".printf(value);
        while (num_str.has_suffix("0")) num_str = num_str.substring(0, num_str.length - 1);
        while (num_str.has_suffix(".")) num_str = num_str.substring(0, num_str.length - 1);
    }
    return sign + num_str + SUFFIXES[suffix_index] + (radix == 2 ? "i" : "");
}

struct Test {
    string num;
    int digits;  // -1: not given
    int radix;    // 0: not given
}

void main() {
    Test[] tests = {
        { "87,654,321", -1, 0 },
        { "-998,877,665,544,332,211,000", 3, 0 },
        { "+112,233", 0, 0 },
        { "16,777,216", 1, 0 },
        { "456,789,100,000,000", 2, 0 },
        { "456,789,100,000,000", 2, 10 },
        { "456,789,100,000,000", 5, 2 },
        { "456,789,100,000.000e+00", 0, 10 },
        { "+16777216", -1, 2 },
        { "1.2e101", -1, 0 }
    };
    foreach (var t in tests) {
        string label = t.num;
        if (t.digits >= 0 || t.radix != 0) {
            label += " " + (t.digits >= 0 ? t.digits.to_string() : "None");
        }
        if (t.radix != 0) label += " %d".printf(t.radix);
        print("%s : %s\n", label, suffize(t.num, t.digits, t.radix == 0 ? 10 : t.radix));
    }
}
