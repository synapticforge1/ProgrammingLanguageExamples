// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (phi and the error rounded to 14 significant digits, ties to even, written like Python's repr, D74). See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class Main {
    // 14 significant digits (D74), an exact tie going to the even digit, in the form of Python's repr
    static String fmt(double x) {
        BigDecimal b = new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN));
        String d = b.unscaledValue().abs().toString();
        int e = d.length() - 1 - b.scale();
        d = d.replaceAll("0+$", "");
        if (d.isEmpty()) d = "0";
        String sign = x < 0 ? "-" : "";
        if (e < -4 || e >= 16) {
            String m = d.length() > 1 ? d.charAt(0) + "." + d.substring(1) : d;
            return sign + m + "e" + (e < 0 ? "-" : "+") + (Math.abs(e) < 10 ? "0" : "") + Math.abs(e);
        }
        if (e < 0) return sign + "0." + "0".repeat(-e - 1) + d;
        if (d.length() <= e + 1) return sign + d + "0".repeat(e + 1 - d.length()) + ".0";
        return sign + d.substring(0, e + 1) + "." + d.substring(e + 1);
    }

    static void iterate() {
        double oldPhi = 1.0, phi = 1.0, limit = 1e-5;
        int iters = 0;
        while (true) {
            phi = 1.0 + 1.0 / oldPhi;
            iters++;
            if (Math.abs(phi - oldPhi) <= limit) break;
            oldPhi = phi;
        }
        System.out.println("Final value of phi : " + fmt(phi));
        double actualPhi = (1.0 + Math.sqrt(5.0)) / 2.0;
        System.out.println("Number of iterations : " + iters);
        System.out.println("Error (approx) : " + fmt(phi - actualPhi));
    }

    public static void main(String[] args) {
        iterate();
    }
}
