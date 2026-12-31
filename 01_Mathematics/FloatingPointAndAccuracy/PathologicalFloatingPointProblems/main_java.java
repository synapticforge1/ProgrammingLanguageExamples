// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the shared test data: its BigRational class is not on the page, so exact values use BigInteger. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
import java.math.BigInteger;

public class Main {
    static final String E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";
    static final BigInteger TEN = BigInteger.TEN;

    static BigInteger pow10(int n) {
        return TEN.pow(n);
    }

    // num / den with 16 decimals, half up
    static String ratio16(BigInteger num, BigInteger den) {
        boolean neg = num.signum() * den.signum() < 0;
        BigInteger d = den.abs();
        BigInteger q = num.abs().multiply(pow10(16)).shiftLeft(1).add(d).divide(d.shiftLeft(1));
        String t = q.toString();
        while (t.length() < 17) {
            t = "0" + t;
        }
        return (neg && q.signum() != 0 ? "-" : "") + t.substring(0, t.length() - 16) + "." + t.substring(t.length() - 16);
    }

    public static void wrongConvergence() {
        // v(n) = N(n) / N(n-1) with N(k+1) = 111 N(k) - 1130 N(k-1) + 3000 N(k-2): the same sequence, in exact integers
        BigInteger[] nn = new BigInteger[101];
        nn[0] = BigInteger.valueOf(1);
        nn[1] = BigInteger.valueOf(2);
        nn[2] = BigInteger.valueOf(-8);
        for (int k = 3; k <= 100; k++) {
            nn[k] = nn[k - 1].multiply(BigInteger.valueOf(111))
                .subtract(nn[k - 2].multiply(BigInteger.valueOf(1130)))
                .add(nn[k - 3].multiply(BigInteger.valueOf(3000)));
        }
        for (int n : new int[] { 3, 4, 5, 6, 7, 8, 20, 30, 50, 100 }) {
            System.out.println(String.format("%4d", n) + " -> " + ratio16(nn[n], nn[n - 1]));
        }
        System.out.println();
    }

    // value = m / 10^s, rounded to 500 significant digits, half to even
    static BigInteger[] round500(BigInteger m, int s) {
        while (true) {
            BigInteger mag = m.abs();
            int d = mag.toString().length();
            if (d <= 500) {
                return new BigInteger[] { m, BigInteger.valueOf(s) };
            }
            int k = d - 500;
            BigInteger p = pow10(k);
            BigInteger[] qr = mag.divideAndRemainder(p);
            int c = qr[1].shiftLeft(1).compareTo(p);
            BigInteger q = qr[0];
            if (c > 0 || (c == 0 && q.testBit(0))) {
                q = q.add(BigInteger.ONE);
            }
            m = m.signum() < 0 ? q.negate() : q;
            s -= k;
        }
    }

    static String balance(int years) {
        String digits = E.replace(".", "");
        BigInteger m = new BigInteger(digits);
        int s = digits.length() - 1;
        m = m.subtract(pow10(s));
        BigInteger[] r = round500(m, s);
        for (int year = 1; year <= years; year++) {
            r = round500(r[0].multiply(BigInteger.valueOf(year)), r[1].intValue());
            r = round500(r[0].subtract(pow10(r[1].intValue())), r[1].intValue());
        }
        return ratio16(r[0], pow10(r[1].intValue()));
    }

    public static void chaoticBankSociety() {
        System.out.println("Bank balance after 25 years =  " + balance(25));
        System.out.println();
        for (int year = 200; year <= 255; year += 5) {
            System.out.println(year + " -> " + balance(year));
        }
        System.out.println();
    }

    public static void siegfriedRump() {
        BigInteger a = BigInteger.valueOf(77617);
        BigInteger b = BigInteger.valueOf(33096);
        BigInteger a2 = a.multiply(a);
        BigInteger b2 = b.multiply(b);
        BigInteger b4 = b2.multiply(b2);
        BigInteger b6 = b4.multiply(b2);
        BigInteger b8 = b4.multiply(b4);
        // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4
        BigInteger clause1 = b6.multiply(BigInteger.valueOf(1335)).divide(BigInteger.valueOf(4));
        BigInteger inner = BigInteger.valueOf(11).multiply(a2).multiply(b2)
            .subtract(b6).subtract(BigInteger.valueOf(121).multiply(b4)).subtract(BigInteger.valueOf(2));
        BigInteger clause2 = a2.multiply(inner);
        BigInteger clause3 = b8.multiply(BigInteger.valueOf(11)).divide(BigInteger.valueOf(2));
        BigInteger twoB = b.shiftLeft(1);
        // the three integer clauses plus a / (2b), over the denominator 2b
        BigInteger num = clause1.add(clause2).add(clause3).multiply(twoB).add(a);
        System.out.println("rump(77617, 33096) =  " + ratio16(num, twoB));
    }

    public static void main(String... args) {
        wrongConvergence();
        chaoticBankSociety();
        siegfriedRump();
    }
}
