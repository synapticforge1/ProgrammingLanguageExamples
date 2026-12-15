// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the shared test data and the single-file form (D42). See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {

    // ---- the library (RC's HailstoneSequence) ----
    public static List<Long> hailstoneSequence(long n) {
        if (n <= 0) {
            throw new IllegalArgumentException("Must be greater than zero.");
        }
        List<Long> sequence = new ArrayList<>();
        sequence.add(n);
        while (n > 1) {
            if ((n & 1) == 0) {
                n /= 2;
            } else {
                n = 3 * n + 1;
            }
            sequence.add(n);
        }
        return sequence;
    }

    // The library's own demo (RC's HailstoneSequence.main).
    static void libraryMain() {
        List<Long> seq = hailstoneSequence(27);
        int len = seq.size();
        System.out.println("hailstone(27) has " + len + " elements, starts with " + seq.subList(0, 4)
                + " and ends with " + seq.subList(len - 4, len) + ".");

        int maxN = 0;
        int maxLength = 0;
        for (int i = 1; i < 100_000; i++) {
            int seqLength = hailstoneSequence(i).size();
            if (seqLength > maxLength) {
                maxLength = seqLength;
                maxN = i;
            }
        }
        System.out.println("Maximum length " + maxLength + " was found for hailstone(" + maxN + ") for numbers <100,000");
    }

    // ---- the client (RC's ExecutableLibrary) ----
    public static void main(String[] args) {
        libraryMain();

        int upto = 100_000;
        Map<Integer, Integer> lengthMap = new HashMap<>();
        for (int n = 1; n < upto; n++) {
            lengthMap.merge(hailstoneSequence(n).size(), 1, Integer::sum);
        }
        int bestLen = 0, best = 0;
        for (Map.Entry<Integer, Integer> e : lengthMap.entrySet()) {
            if (e.getValue() > best) {
                best = e.getValue();
                bestLen = e.getKey();
            }
        }
        System.out.println("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<" + upto
                + ", is " + bestLen + ". It occurs " + best + " times.");
    }
}
