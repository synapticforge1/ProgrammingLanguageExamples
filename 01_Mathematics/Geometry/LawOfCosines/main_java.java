// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's loops are kept (val, c = (int) (sqrt(val) + .5)); the triples are now collected sorted and printed as main_py.py prints them.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class Main {

    public static void main(String[] args) {
        generateTriples(13);
        generateTriples60(10000);
    }

    private static void generateTriples(int max) {
        System.out.printf("Integer triangular triples for sides 1..%d:%n", max);
        int[] angles = {90, 60, 120};
        int[] coeffs = {0, -1, 1};
        for ( int k = 0 ; k < 3 ; k++ ) {
            int coeff = coeffs[k];
            List<int[]> found = new ArrayList<>();
            for ( int a = 1 ; a <= max ; a++ ) {
                for ( int b = 1 ; b <= a ; b++ ) {
                    int val = a*a + b*b + coeff*a*b;
                    int c = (int) (Math.sqrt(val) + .5d);
                    if ( c > max ) {
                        break;
                    }
                    if ( c*c == val ) {
                        int[] t = {a, b, c};
                        Arrays.sort(t);
                        found.add(t);
                    }
                }
            }
            found.sort(Arrays::compare);
            StringBuilder sb = new StringBuilder();
            for ( int[] t : found ) {
                if ( sb.length() > 0 ) {
                    sb.append(", ");
                }
                sb.append(String.format("(%d, %d, %d)", t[0], t[1], t[2]));
            }
            System.out.printf("  %3d degrees has %d solutions:%n    [%s]%n", angles[k], found.size(), sb);
        }
    }

    private static void generateTriples60(int max) {
        int count = 0;
        for ( int a = 1 ; a <= max ; a++ ) {
            for ( int b = 1 ; b < a ; b++ ) {
                int val = a*a + b*b - a*b;
                int c = (int) (Math.sqrt(val) + .5d);
                if ( c*c == val ) {
                    count++;
                }
            }
        }
        System.out.printf("Extra credit: %d%n", count);
    }

}
