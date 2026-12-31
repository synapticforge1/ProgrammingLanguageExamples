// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data; the naive method is added and replicate no longer adds one character too many. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
import java.util.Locale;
import static java.lang.Math.pow;
import static java.util.Arrays.stream;
import static java.util.stream.Collectors.joining;
import static java.util.stream.IntStream.range;

public class Main {
    static long state = 1;

    static double nextNumber() {
        state = state * 48271 % 2147483647;
        return state / 2147483647.0;
    }

    static double[] stdDevMeanNaive(double[] numbers) {
        if (numbers.length == 0)
            return new double[]{0.0, 0.0};

        double mean = stream(numbers).sum() / numbers.length;
        double sum = stream(numbers).map(x -> pow(x - mean, 2)).sum();
        return new double[]{pow(sum / numbers.length, 0.5), mean};
    }

    static double[] stdDevMean(double[] numbers) {
        if (numbers.length == 0)
            return new double[]{0.0, 0.0};

        double sx = 0.0, sxx = 0.0;
        long n = 0;
        for (double x : numbers) {
            sx += x;
            sxx += pow(x, 2);
            n++;
        }
        return new double[]{pow((n * sxx - pow(sx, 2)), 0.5) / n, sx / n};
    }

    static String replicate(int n, String s) {
        return range(0, n).mapToObj(i -> s).collect(joining());
    }

    static void showHistogram01(double[] numbers) {
        final int maxWidth = 50;
        long[] bins = new long[10];

        for (double x : numbers)
            bins[(int) (x * bins.length)]++;

        long maxFreq = stream(bins).max().getAsLong();

        for (int i = 0; i < bins.length; i++)
            System.out.printf("%3.1f: %s%n", i / (double) bins.length,
                    replicate((int) (bins[i] * maxWidth / maxFreq), "+"));
        System.out.println();
    }

    public static void main(String[] a) {
        // Note (Java): printf follows the system's language (0,500 on a German one), so Locale.ROOT fixes the decimal point.
        Locale.setDefault(Locale.ROOT);
        for (int p = 1; p < 6; p++) {
            double[] n = range(0, (int) pow(10, p))
                    .mapToDouble(i -> nextNumber()).toArray();

            System.out.println("\n##\n## " + (int) pow(10, p) + " numbers\n##");
            double[] res = stdDevMeanNaive(n);
            System.out.printf("  Naive  method: sd: %8.6f, mean: %8.6f%n", res[0], res[1]);
            res = stdDevMean(n);
            System.out.printf("  Second method: sd: %8.6f, mean: %8.6f%n", res[0], res[1]);
            System.out.println();
            showHistogram01(n);
        }
    }
}
