// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    static String show(Object v) {
        return v instanceof String ? "'" + v + "'" : String.valueOf(v);
    }

    static <T extends Comparable<T>> void compare(T a, T b) {
        int c = a.compareTo(b);
        System.out.println();
        if (c < 0) System.out.println(show(a) + " is strictly less than " + show(b));
        if (c <= 0) System.out.println(show(a) + " is less than or equal to " + show(b));
        if (c > 0) System.out.println(show(a) + " is strictly greater than " + show(b));
        if (c >= 0) System.out.println(show(a) + " is greater than or equal to " + show(b));
        if (a.equals(b)) System.out.println(show(a) + " is equal to " + show(b));
        if (!a.equals(b)) System.out.println(show(a) + " is not equal to " + show(b));
    }

    public static void main(String[] args) {
        compare("YUP", "YUP");
        compare("BALL", "BELL");
        compare("24", "123");
        compare(24, 123);
        compare(5, 5);
    }
}
