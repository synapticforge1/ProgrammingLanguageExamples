// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the JDK alone (the solution takes regularizedGammaQ from Apache Commons Math). See ATTRIBUTION.md.
// regularizedGammaQ is written out here: a power series for small x, a continued fraction for large x.
import static java.lang.Math.abs;
import static java.lang.Math.exp;
import static java.lang.Math.log;
import static java.lang.Math.pow;
import java.util.Arrays;
import java.util.Locale;
import static java.util.Arrays.stream;

public class Main {

    // Lanczos approximation of log(gamma(x)) for x >= 0.5
    static double logGamma(double x) {
        double[] p = {676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.61502916214059,
            12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7};
        double sum = 0.99999999999980993;
        for (int i = 0; i < p.length; i++)
            sum += p[i] / (x + i);
        double t = x + 6.5;
        return 0.5 * log(2 * Math.PI) + (x - 0.5) * log(t) - t + log(sum);
    }

    // Q(a, x): the upper incomplete gamma function divided by gamma(a), for a >= 0.5 and x >= 0
    static double regularizedGammaQ(double a, double x) {
        if (x == 0)
            return 1;
        double scale = exp(a * log(x) - x - logGamma(a));
        if (x < a + 1) { // 1 - P(a, x), with P from its power series
            double term = 1 / a, sum = term;
            for (int n = 1; abs(term) > 1e-17 * abs(sum); n++) {
                term *= x / (a + n);
                sum += term;
            }
            return 1 - scale * sum;
        }
        // the continued fraction of Q(a, x), by Lentz's method
        double b = x + 1 - a, c = 1e300, d = 1 / b, h = d;
        for (int n = 1; n <= 1000; n++) {
            double an = -n * (n - a);
            b += 2;
            d = 1 / (an * d + b);
            c = b + an / c;
            h *= d * c;
            if (abs(d * c - 1) < 1e-15)
                break;
        }
        return scale * h;
    }

    static double x2Dist(double[] data) {
        double avg = stream(data).sum() / data.length;
        double sqs = stream(data).reduce(0, (a, b) -> a + pow((b - avg), 2));
        return sqs / avg;
    }

    static double x2Prob(double dof, double distance) {
        return regularizedGammaQ(dof / 2, distance / 2);
    }

    static boolean x2IsUniform(double[] data, double significance) {
        return x2Prob(data.length - 1.0, x2Dist(data)) > significance;
    }

    public static void main(String[] a) {
        double[][] dataSets = {{199809, 200665, 199607, 200270, 199649},
        {522573, 244456, 139979, 71531, 21461}};

        for (double[] ds : dataSets) {
            int dof = ds.length - 1;
            double dist = x2Dist(ds);
            double prob = x2Prob(dof, dist);
            System.out.println("Data set: " + Arrays.toString(stream(ds).mapToLong(d -> (long) d).toArray()));
            // Note (Java): number formats follow the system's language (0,3866 on a German one), so Locale.ROOT is given.
            System.out.printf(Locale.ROOT, "dof: %d distance: %.4f%n", dof, dist);
            System.out.printf(Locale.ROOT, "probability: %.4f%n", prob);
            System.out.println("uniform?  " + (x2IsUniform(ds, 0.05) ? "Yes" : "No"));
        }
    }
}
