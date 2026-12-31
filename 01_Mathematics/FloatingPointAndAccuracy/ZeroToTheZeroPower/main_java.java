// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses Math.pow; a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
import java.util.Locale;

public class Main {
    static String decimalPow(double base, int exponent) {
        if (base == 0.0 && exponent == 0) throw new ArithmeticException("InvalidOperation");
        return "0";
    }

    public static void main(String[] args) {
        String[] label = {"0", "0.0", "0", "0", "-0.0", "-0.0"};
        boolean[] decimal = {false, false, true, false, false, true};
        double[] value = {0.0, 0.0, 0.0, 0.0, -0.0, -0.0};
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < 6; i++) {
            for (int j = 0; j < 6; j++) {
                String ans;
                try {
                    if (!decimal[i]) ans = String.format(Locale.ROOT, "%.1f", Math.pow(value[i], value[j]));
                    else ans = decimalPow(value[i], (int) value[j]);
                } catch (ArithmeticException e) {
                    ans = "<Exception raised>";
                }
                out.append(String.format("%5s ** %-5s =   %s\n", label[i], label[j], ans));
            }
        }
        System.out.print(out);
    }
}
