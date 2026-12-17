// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.HashMap;
import java.util.Map;

public class Main {

    public static void main(final String args[]) {
        int max = 20;
        StringBuilder fs = new StringBuilder("[");
        StringBuilder ms = new StringBuilder("[");
        for (int i = 0; i < max; i++) {
            if (i > 0) { fs.append(", "); ms.append(", "); }
            fs.append(f(i));
            ms.append(m(i));
        }
        System.out.println(fs.append("]"));
        System.out.println(ms.append("]"));
    }

    private static Map<Integer,Integer> F_MAP = new HashMap<>();

    private static int f(final int n) {
        if ( F_MAP.containsKey(n) ) {
            return F_MAP.get(n);
        }
        int fn = n == 0 ? 1 : n - m(f(n - 1));
        F_MAP.put(n, fn);
        return fn;
    }

    private static Map<Integer,Integer> M_MAP = new HashMap<>();

    private static int m(final int n) {
        if ( M_MAP.containsKey(n) ) {
            return M_MAP.get(n);
        }
        int mn = n == 0 ? 0 : n - f(m(n - 1));
        M_MAP.put(n, mn);
        return mn;
    }
}
