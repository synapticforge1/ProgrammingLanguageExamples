// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.stream.Stream;

public class Main {
    public static void main(String... args) {
        String sA = "lions, tigers, and";
        String sB = "bears, oh my!";
        String sC = "(from the \"Wizard of OZ\")";
        System.out.printf("Before: x = %s; y = %s; z = %s%n", sA, sB, sC);
        Object[] sortedStr = Stream.of(sA, sB, sC).sorted().toArray();
        sA = (String) sortedStr[0];
        sB = (String) sortedStr[1];
        sC = (String) sortedStr[2];
        System.out.printf("After:  x = %s; y = %s; z = %s%n", sA, sB, sC);

        int iA = 77444;
        int iB = -12;
        int iC = 0;
        System.out.printf("Before: x = %d; y = %d; z = %d%n", iA, iB, iC);
        int[] sortedInt = Stream.of(iA, iB, iC).sorted().mapToInt(Integer::intValue).toArray();
        iA = sortedInt[0];
        iB = sortedInt[1];
        iC = sortedInt[2];
        System.out.printf("After:  x = %d; y = %d; z = %d%n", iA, iB, iC);
    }
}
