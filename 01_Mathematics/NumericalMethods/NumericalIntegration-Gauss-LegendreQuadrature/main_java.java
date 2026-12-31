// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The rule runs for 3 to 9 nodes (N is a variable). The listing of the roots and weights is left out.
import static java.lang.Math.*;
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.function.Function;

public class Main {
    static int N;

    static double[] lroots;
    static double[] weight;
    static double[][] lcoef;

    static void legeCoef() {
        lcoef = new double[N + 1][N + 1];
        lcoef[0][0] = lcoef[1][1] = 1;

        for (int n = 2; n <= N; n++) {

            lcoef[n][0] = -(n - 1) * lcoef[n - 2][0] / n;

            for (int i = 1; i <= n; i++) {
                lcoef[n][i] = ((2 * n - 1) * lcoef[n - 1][i - 1]
                        - (n - 1) * lcoef[n - 2][i]) / n;
            }
        }
    }

    static double legeEval(int n, double x) {
        double s = lcoef[n][n];
        for (int i = n; i > 0; i--)
            s = s * x + lcoef[n][i - 1];
        return s;
    }

    static double legeDiff(int n, double x) {
        return n * (x * legeEval(n, x) - legeEval(n - 1, x)) / (x * x - 1);
    }

    static void legeRoots() {
        lroots = new double[N];
        weight = new double[N];
        double x, x1;
        for (int i = 1; i <= N; i++) {
            x = cos(PI * (i - 0.25) / (N + 0.5));
            // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
            do {
                x1 = x;
                x -= legeEval(N, x) / legeDiff(N, x);
            } while (abs(x - x1) > 1e-14);

            lroots[i - 1] = x;

            x1 = legeDiff(N, x);
            weight[i - 1] = 2 / ((1 - x * x) * x1 * x1);
        }
    }

    static double legeInte(Function<Double, Double> f, double a, double b) {
        double c1 = (b - a) / 2, c2 = (b + a) / 2, sum = 0;
        for (int i = 0; i < N; i++)
            sum += weight[i] * f.apply(c1 * lroots[i] + c2);
        return c1 * sum;
    }

    // 10 significant digits without trailing zeros
    // Note (Java): %.10g keeps trailing zeros (19.85369200), unlike C's, so BigDecimal rounds and strips them.
    static String fmt(double x) {
        return new BigDecimal(x).round(new MathContext(10, RoundingMode.HALF_EVEN)).stripTrailingZeros().toPlainString();
    }

    public static void main(String[] args) {
        for (N = 3; N <= 9; N++) {
            legeCoef();
            legeRoots();
            System.out.println(N + "   " + fmt(legeInte(x -> exp(x), -3, 3)));
        }
    }
}
