// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
import java.math.BigInteger;
import java.util.Arrays;
import java.util.Locale;
import java.util.function.IntFunction;

public class Main {
    static final long BILLION = 1_000_000_000;

    // The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits
    // are all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one
    // digit of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
    static String oneDigitAtATime(int n) {
        int passes = n + 10;
        int[] rest = new int[passes * 10 / 3 + 10];
        Arrays.fill(rest, 2);
        char[] digits = new char[passes];
        for (int done = 0; done < passes; done++) {
            int carry = 0;
            for (int i = rest.length - 1; i > 0; i--) {
                int number = rest[i] * 10 + carry;
                int whole = number / (2 * i + 1);
                rest[i] = number - whole * (2 * i + 1);
                carry = whole * i;
            }
            int number = rest[0] * 10 + carry;
            int digit = number / 10;
            rest[0] = number % 10;
            // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
            if (digit == 10) {
                digit = 0;
                int last = done - 1;
                while (digits[last] == '9') digits[last--] = '0';
                digits[last]++;
            }
            digits[done] = (char) ('0' + digit);
        }
        return new String(digits, 0, n);
    }

    // The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass
    // can leave out the last 30 places of the one before. The last group is a spare one.
    static String nineDigitsAtATime(int n) {
        int passes = (n + 7) / 9 + 1;
        int[] rest = new int[passes * 30 + 10];
        Arrays.fill(rest, 2);
        long[] groups = new long[passes];
        for (int done = 0; done < passes; done++) {
            long carry = 0;
            for (int i = (passes - done) * 30 + 9; i > 0; i--) {
                long number = rest[i] * BILLION + carry;
                long whole = number / (2 * i + 1);
                rest[i] = (int) (number - whole * (2 * i + 1));
                carry = whole * i;
            }
            if (done == 0) {
                carry += 2 * BILLION; // the first group is 3141592653
            } else if (carry >= BILLION) {
                carry -= BILLION;
                int last = done - 1;
                while (groups[last] == BILLION - 1) groups[last--] = 0;
                groups[last]++;
            }
            groups[done] = carry;
        }
        StringBuilder digits = new StringBuilder();
        for (long group : groups) digits.append("%09d".formatted(group));
        return digits.substring(0, n);
    }

    record Sum(BigInteger p, BigInteger q, BigInteger t) {}

    static BigInteger big(long value) { return BigInteger.valueOf(value); }

    // Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after
    // them have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large
    // numbers.
    static Sum addTerms(long a, long b) {
        if (b - a <= 8) {
            BigInteger p = BigInteger.ONE, q = BigInteger.ONE, t = BigInteger.ZERO;
            for (long k = a; k < b; k++) {
                if (k > 0) {
                    p = p.multiply(big((6 * k - 5) * (2 * k - 1) * (6 * k - 1)));
                    BigInteger factor = big(k * k * k).multiply(big(10939058860032000L));
                    q = q.multiply(factor);
                    t = t.multiply(factor);
                }
                BigInteger term = p.multiply(big(545140134 * k + 13591409));
                t = k % 2 == 1 ? t.subtract(term) : t.add(term);
            }
            return new Sum(p, q, t);
        }
        long middle = (a + b) / 2;
        Sum left = addTerms(a, middle), right = addTerms(middle, b);
        return new Sum(left.p.multiply(right.p), left.q.multiply(right.q), left.t.multiply(right.q).add(left.p.multiply(right.t)));
    }

    // Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
    static String allAtOnce(int n) {
        Sum sum = addTerms(0, n / 14 + 2);
        BigInteger root = BigInteger.TEN.pow(2 * n + 10).multiply(big(10005)).sqrt(); // has 6 digits more than needed
        return root.multiply(big(426880)).multiply(sum.q).divide(sum.t.multiply(big(1_000_000))).toString();
    }

    static void report(String name, int n, IntFunction<String> piDigits) {
        long start = System.nanoTime();
        String digits = piDigits.apply(n);
        double ms = (System.nanoTime() - start) / 1e6;
        int sum = digits.chars().map(digit -> digit - '0').sum();
        System.out.printf("%s, %d digits: ends in %s, sum of the digits = %d%n", name, n, digits.substring(n - 10), sum);
        System.err.printf(Locale.ROOT, "%s, %d digits: %.3f ms%n", name, n, ms);
    }

    public static void main(String[] args) {
        report("One digit at a time", 1000, Main::oneDigitAtATime);
        report("Nine digits at a time", 1000, Main::nineDigitsAtATime);
        report("All at once", 1000, Main::allAtOnce);
        report("All at once", 10000, Main::allAtOnce);
    }
}
