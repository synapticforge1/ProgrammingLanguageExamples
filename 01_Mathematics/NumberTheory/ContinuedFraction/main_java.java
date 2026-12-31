// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used double (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
// (the RC backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with BigInteger) and the 50 digits are cut by one
// long division, rounded half to even.
import java.math.BigInteger;
import java.util.*;
import java.util.function.Function;
import java.io.PrintStream;

public class Main {
    static String calc(Function<Integer, Integer[]> f, int n) {
        BigInteger p = BigInteger.ZERO, q = BigInteger.ONE;
        for (int ni = n; ni >= 1; ni--) {
            Integer[] c = f.apply(ni);
            BigInteger np = BigInteger.valueOf(c[1]).multiply(q);
            q = BigInteger.valueOf(c[0]).multiply(q).add(p);
            p = np;
        }
        BigInteger r = BigInteger.valueOf(f.apply(0)[0]).multiply(q).add(p);
        BigInteger[] dr = r.multiply(BigInteger.TEN.pow(50)).divideAndRemainder(q);
        BigInteger quo = dr[0];
        int c = dr[1].shiftLeft(1).compareTo(q);
        if (c > 0 || (c == 0 && quo.testBit(0))) quo = quo.add(BigInteger.ONE);
        String s = quo.toString();
        while (s.length() < 51) s = "0" + s;
        return s.substring(0, s.length() - 50) + "." + s.substring(s.length() - 50);
    }

    public static void main(String[] args) throws Exception {
        System.setOut(new PrintStream(System.out, true, "UTF-8"));
        List<Function<Integer, Integer[]>> fList = new ArrayList<>();
        fList.add(n -> new Integer[]{n > 0 ? 2 : 1, 1});
        fList.add(n -> new Integer[]{n > 0 ? n : 2, n > 1 ? (n - 1) : 1});
        fList.add(n -> new Integer[]{n > 0 ? 6 : 3, (2 * n - 1) * (2 * n - 1)});
        String[] names = {"sqrt(2) ~ ", "e       ~ ", "pi      ~ "};
        for (int i = 0; i < 3; i++)
            System.out.println(names[i] + calc(fList.get(i), 200));
    }
}
