// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Arrays;
import java.util.List;

public class Main {
    private static final String suffixes = " KMGTPEZYXWVU";
    private static final BigDecimal GGOOL = googol();

    private static BigDecimal googol() {
        BigDecimal g1 = new BigDecimal("10000000000");
        BigDecimal g = new BigDecimal("10000000000");
        for (int i = 2; i <= 10; i++) {
            g = g.multiply(g1);
        }
        return g;
    }

    private static void suffize(String arg) {
        String[] fields = arg.trim().split("\\s+");
        String a = fields[0].replace(",", "");
        if (a.isEmpty()) {
            a = "0";
        }

        int places = -1;
        int base = 10;
        String label = fields[0];

        switch (fields.length) {
            case 1:
                break;
            case 2:
                places = Integer.parseInt(fields[1]);
                label = fields[0] + " " + fields[1];
                break;
            case 3:
                if (fields[1].equals(",")) {
                    label = fields[0] + " None " + fields[2];
                } else {
                    places = Integer.parseInt(fields[1]);
                    label = fields[0] + " " + fields[1] + " " + fields[2];
                }
                base = Integer.parseInt(fields[2]);
                if (base != 2 && base != 10) {
                    base = 10;
                }
                break;
        }

        String sign = "";
        if (a.charAt(0) == '+' || a.charAt(0) == '-') {
            sign = String.valueOf(a.charAt(0));
            a = a.substring(1);
        }

        BigDecimal b = new BigDecimal(a);
        BigDecimal d;
        boolean g = b.compareTo(GGOOL) >= 0;

        if (!g && base == 2) {
            d = new BigDecimal("1024");
        } else if (!g && base == 10) {
            d = new BigDecimal("1000");
        } else {
            d = GGOOL;
        }

        int c = 0;
        while (b.compareTo(d) >= 0 && c < 12) {
            b = b.divide(d, 500, RoundingMode.HALF_UP);
            c++;
        }

        String suffix;
        if (!g) {
            suffix = String.valueOf(suffixes.charAt(c));
        } else {
            suffix = "googol";
        }

        if (base == 2) {
            suffix += "i";
        }

        String num;
        if (places >= 0) {
            num = String.format(java.util.Locale.ROOT, "%." + places + "f", b);
        } else {
            // no digits given: three decimals, trailing zeros dropped (as main_py)
            num = b.setScale(3, RoundingMode.HALF_EVEN).toPlainString().replaceAll("0+$", "").replaceAll("\\.$", "");
        }
        System.out.println(label + " : " + sign + num + suffix);
    }

    public static void main(String[] args) {
        List<String> tests = Arrays.asList(
            "87,654,321",
            "-998,877,665,544,332,211,000      3",
            "+112,233                          0",
            "16,777,216                        1",
            "456,789,100,000,000               2",
            "456,789,100,000,000               2      10",
            "456,789,100,000,000               5       2",
            "456,789,100,000.000e+00           0      10",
            "+16777216                         ,       2",
            "1.2e101"
        );

        for (String test : tests) {
            suffize(test);
        }
    }
}
