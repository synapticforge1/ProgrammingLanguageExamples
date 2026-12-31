// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// decimalToFraction and gcf are the RC code (the page's first block); the class and main are added, and fractionToDecimal is left out.
public class Main {

    public static void main(String[] args) {
        for (double d : new double[] {0.9054054, 0.518518, 0.75})
            System.out.println(d + " " + decimalToFraction(d));
        for (String s : "0.9054054 0.518518 0.75".split(" "))
            System.out.println(s + " " + decimalToFraction(Double.parseDouble(s)));
    }

    static String decimalToFraction(double value) {
        String string = String.valueOf(value);
        string = string.substring(string.indexOf('.') + 1);
        int numerator = Integer.parseInt(string);
        int denominator = (int) Math.pow(10, string.length());
        int gcf = gcf(numerator, denominator);
        if (gcf != 0) {
            numerator /= gcf;
            denominator /= gcf;
        }
        int integer = (int) value;
        if (integer != 0)
            return "%d %d/%d".formatted(integer, numerator, denominator);
        return "%d/%d".formatted(numerator, denominator);
    }

    static int gcf(int valueA, int valueB) {
        if (valueB == 0) return valueA;
        else return gcf(valueB, valueA % valueB);
    }
}
