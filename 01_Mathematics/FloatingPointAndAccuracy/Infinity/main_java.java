// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static double getInf() {
        return Double.POSITIVE_INFINITY; // defined as 1.0/0.0
    }

    static void show(double x) {
        System.out.println(Double.isInfinite(x));
        System.out.println(Double.isFinite(x));
        System.out.println((x < 0) + " " + (x > 0));
    }

    public static void main(String[] args) {
        show(getInf());  // +infinity
        show(-getInf()); // -infinity
    }
}
