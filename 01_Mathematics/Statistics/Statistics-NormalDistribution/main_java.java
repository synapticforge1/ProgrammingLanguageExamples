// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (cosine before sine, 50 bins from min to max). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: java.util.Random.nextGaussian().
import static java.lang.Math.*;
import static java.util.Arrays.stream;
import java.util.Locale;
import java.util.function.DoubleSupplier;
import java.util.stream.DoubleStream;

public class Main implements DoubleSupplier {

    private double mu, sigma;
    private double[] state = new double[2];
    private int index = state.length;
    private long seed = 1;

    Main(double m, double s) {
        mu = m;
        sigma = s;
    }

    static double[] meanStdDev(double[] numbers) {
        if (numbers.length == 0)
            return new double[]{0.0, 0.0};

        double sx = 0.0, sxx = 0.0;
        long n = 0;
        for (double x : numbers) {
            sx += x;
            sxx += pow(x, 2);
            n++;
        }

        return new double[]{sx / n, pow((n * sxx - pow(sx, 2)), 0.5) / n};
    }

    static void showHistogram(double[] numbers, double min, double max) {
        long[] bins = new long[50];
        double width = (max - min) / bins.length;

        for (double x : numbers) // the largest value lies on the last edge
            bins[min((int) ((x - min) / width), bins.length - 1)]++;

        System.out.println("Histogram data:");
        for (int i = 0; i < bins.length; i++) {
            double start = min + i * width;
            System.out.printf("Bin %d: [%.2f, %.2f] Count: %d%n", i + 1, start, start + width, bins[i]);
        }
    }

    // the next uniform value, never 0
    private double random() {
        seed = seed * 48271 % 2147483647;
        return seed / 2147483647.0;
    }

    @Override
    public double getAsDouble() {
        index++;
        if (index >= state.length) {
            double r = sqrt(-2 * log(random())) * sigma;
            double x = 2 * PI * random();
            state = new double[]{mu + r * cos(x), mu + r * sin(x)};
            index = 0;
        }
        return state[index];

    }

    public static void main(String[] args) {
        // Note (Java): printf follows the system's language (0,500 on a German one), so Locale.US fixes the decimal point.
        Locale.setDefault(Locale.US);
        double[] data = DoubleStream.generate(new Main(50.0, 4.0)).limit(100_000)
                .toArray();

        double[] res = meanStdDev(data);
        double min = stream(data).min().getAsDouble();
        double max = stream(data).max().getAsDouble();
        System.out.printf("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values%n",
                res[0], res[1], max, min, data.length);

        showHistogram(data, min, max);
    }
}
