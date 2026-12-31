// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;

public class Main {
    private static boolean isLong(double d) {
        return isLong(d, 0.0);
    }

    private static boolean isLong(double d, double tolerance) {
        return (d - Math.floor(d)) <= tolerance || (Math.ceil(d) - d) <= tolerance;
    }

    private static class Complex {
        double real;
        double imag;

        Complex(double real, double imag) {
            this.real = real;
            this.imag = imag;
        }

        boolean isLong() {
            return Main.isLong(real) && imag == 0.0;
        }
    }

    private static String py(boolean b) {
        return b ? "True" : "False";
    }

    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, true, StandardCharsets.UTF_8);
        Complex[] list = {
            new Complex(1.0, 0), new Complex(2, 0), new Complex(3.0, 0.0),
            new Complex(4.1, 0), new Complex(3, 4), new Complex(5.6, 0)
        };
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.length; i++) {
            if (i > 0) sb.append(", ");
            sb.append(py(list[i].isLong()));
        }
        out.println(sb.append("]"));

        out.println(py(isLong(25.000000)));
        out.println(py(isLong(24.999999)));
        out.println(py(isLong(25.000100)));
        out.println(py(isLong(-2.1e120)));
        out.println(py(isLong(-5e-2)));
        out.println(py(isLong(Double.NaN)));
        out.println(py(isLong(Double.POSITIVE_INFINITY)));
        out.println(py(new Complex(5.0, 0.0).isLong()));
        out.println(py(new Complex(5.0, -5.0).isLong()));
    }
}
