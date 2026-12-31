// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
import static java.lang.Math.abs;
import java.util.*;
import java.util.function.IntSupplier;

public class Main {

    static final long M = 2147483647L;
    static long state = 1;

    static int dice5() {
        state = state * 48271 % M;
        return (int) (state * 5 / M) + 1;
    }

    static void distCheck(IntSupplier f, int nRepeats, double delta) {
        Map<Integer, Integer> counts = new HashMap<>();

        for (int i = 0; i < nRepeats; i++)
            counts.compute(f.getAsInt(), (k, v) -> v == null ? 1 : v + 1);

        int target = nRepeats / counts.size();
        int deltaCount = (int) (delta / 100.0 * target);

        System.out.println("Repetitions = " + nRepeats + ", Expected = " + target);
        System.out.println("Tolerance = " + delta + "%, Max Error = " + deltaCount + "\n");
        System.out.println("Integer   Occurrences   Error  Acceptable");

        counts.keySet().stream().sorted().forEach(k -> {
            int error = abs(target - counts.get(k));
            System.out.printf("  %d        %5d      %5d     %s%n", k, counts.get(k), error,
                    error <= deltaCount ? "Yes" : "No");
        });

        boolean allAcceptable = counts.values().stream().allMatch(v -> abs(target - v) <= deltaCount);
        System.out.println("\nAcceptable overall: " + (allAcceptable ? "Yes" : "No"));
    }

    public static void main(String[] a) {
        distCheck(Main::dice5, 1_000_000, 0.5);
        System.out.println();
        distCheck(Main::dice5, 100_000, 0.5);
    }
}
