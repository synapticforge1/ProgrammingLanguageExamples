// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the shared test data and output. See ATTRIBUTION.md.
import static java.lang.System.out;
import static java.util.Arrays.stream;
import static java.util.Comparator.comparing;

import java.util.ArrayList;
import java.util.List;

public interface ParallelCalculations {
    public static final long[] NUMBERS = {
        112272537195293L,
        112582718962171L,
        112272537095293L,
        115280098190773L,
        115797840077099L,
        1099726829285419L
    };

    public static void main(String... arguments) {
        out.println("For these numbers:");
        for (long n : NUMBERS) out.println(n);

        // Parallel stream: {lowest factor, number} pairs; max() on a stream of pairs is deterministic here.
        long[] best = stream(NUMBERS)
            .parallel()
            .mapToObj(ParallelCalculations::minimalPrimeFactor)
            .max(comparing((long[] a) -> a[0]).thenComparing(a -> a[1]))
            .get();

        out.printf("The one with the largest minimum prime factor is %d:%n", best[1]);
        List<Long> factors = new ArrayList<>();
        long n = best[1], low = best[0];
        while (n > 1) {
            factors.add(low);
            n /= low;
            low = minimalPrimeFactor(n, Math.max(low, 3))[0];
        }
        out.println("All its prime factors in order are: " + factors);
    }

    public static long[] minimalPrimeFactor(long n) {
        return minimalPrimeFactor(n, 2);
    }

    public static long[] minimalPrimeFactor(long n, long start) {
        for (long i = start; n >= i * i; i++) {
            if (n % i == 0) {
                return new long[]{i, n};
            }
        }
        return new long[]{n, n};
    }
}
