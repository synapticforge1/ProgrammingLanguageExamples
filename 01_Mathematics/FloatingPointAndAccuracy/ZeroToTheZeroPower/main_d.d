// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0.
// A float or int base uses the ^^ operator (as the RC code); a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
import std.stdio;
import std.format : format;
import std.string : leftJustify, rightJustify;

string decimalPow(double base, int exponent) {
    if (base == 0.0 && exponent == 0) throw new Exception("InvalidOperation");
    return "0";
}

void main() {
    string[6] label = ["0", "0.0", "0", "0", "-0.0", "-0.0"];
    bool[6] decimal = [false, false, true, false, false, true];
    double[6] value = [0.0, 0.0, 0.0, 0.0, -0.0, -0.0];
    foreach (i; 0 .. 6) {
        foreach (j; 0 .. 6) {
            string ans;
            try {
                ans = decimal[i] ? decimalPow(value[i], cast(int) value[j])
                                 : format("%.1f", value[i] ^^ value[j]);
            } catch (Exception e) {
                ans = "<Exception raised>";
            }
            writeln(rightJustify(label[i], 5), " ** ", leftJustify(label[j], 5), " =   ", ans);
        }
    }
}
