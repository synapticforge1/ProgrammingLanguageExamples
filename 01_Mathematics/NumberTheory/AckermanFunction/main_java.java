// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.math.BigInteger;

public class Main {
    public static BigInteger ack(BigInteger m, BigInteger n) {
        return m.equals(BigInteger.ZERO)
                ? n.add(BigInteger.ONE)
                : ack(m.subtract(BigInteger.ONE),
                            n.equals(BigInteger.ZERO) ? BigInteger.ONE : ack(m, n.subtract(BigInteger.ONE)));
    }

    public static void main(String[] args) {
        for (int m = 0; m <= 4; m++) {
            for (int n = 0; n < 5 - m; n++) {
                System.out.println("A(" + m + ", " + n + ") = " + ack(BigInteger.valueOf(m), BigInteger.valueOf(n)));
            }
        }
    }
}
