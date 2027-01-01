// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.function.IntFunction;
import java.util.stream.Collectors;

public class Main {
    // Math.pow works with doubles, so this multiplies integers.
    static long power(long base, int exponent) {
        long result = 1;
        for (int i = 0; i < exponent; i++) result *= base;
        return result;
    }

    static long[] digitPowers(int length) {
        long[] power = new long[10];
        for (int d = 0; d < 10; d++) power[d] = power(d, length);
        return power;
    }

    // Tests every number; takes the digits off with division and looks their powers up in a table.
    static List<Long> byDivision(int maxLen) {
        List<Long> found = new ArrayList<>();
        for (int length = 1; length <= maxLen; length++) {
            long[] power = digitPowers(length);
            long end = power(10, length);
            for (long n = length == 1 ? 0 : end / 10; n < end; n++) {
                long total = 0;
                for (long rest = n; rest > 0; rest /= 10) total += power[(int) (rest % 10)];
                if (total == n) found.add(n);
            }
        }
        return found;
    }

    // Tests every number; reads the digits from its text and computes each power again.
    static List<Long> byText(int maxLen) {
        List<Long> found = new ArrayList<>();
        long end = power(10, maxLen);
        for (long n = 0; n < end; n++) {
            String text = Long.toString(n);
            long total = 0;
            for (int i = 0; i < text.length(); i++) total += power(text.charAt(i) - '0', text.length());
            if (total == n) found.add(n);
        }
        return found;
    }

    // Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
    // Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one long, 4 bits per digit. A table
    // gives the counts of three digits at a time, so the check is five additions and one comparison, without a branch per digit.
    static class Combinations {
        static final int MAX_LEN = 15; // the largest count that fits in 4 bits
        final long[] countsOf = new long[1000];
        final List<Long> found = new ArrayList<>();
        long[] power;
        long low, high; // the sums with the right number of digits: low <= total < high

        Combinations() {
            for (int i = 0; i < 1000; i++) countsOf[i] = one(i / 100) + one(i / 10 % 10) + one(i % 10);
        }

        // The digit `d`, counted once.
        static long one(int d) {
            return 1L << (4 * d);
        }

        void check(long total, long counts) {
            if (total < low || total >= high) return;
            long seen = 0, rest = total;
            for (int i = 0; i < MAX_LEN; i += 3) {
                seen += countsOf[(int) (rest % 1000)];
                rest /= 1000;
            }
            if (seen == counts) found.add(total);
        }

        // Fills `places` more places with the digits from `digit` down to 0.
        void extend(int digit, int places, long total, long counts) {
            if (digit == 0) {
                check(total, counts + places); // zeros add nothing to the sum
                return;
            }
            for (int left = places; left >= 0; left--) {
                extend(digit - 1, left, total, counts);
                total += power[digit];
                counts += one(digit);
            }
        }

        List<Long> search(int maxLen) {
            for (int length = 1; length <= maxLen; length++) {
                power = digitPowers(length);
                high = power(10, length);
                low = length == 1 ? 0 : high / 10;
                extend(9, length, 0, MAX_LEN - length); // the check always reads 15 digits, so count the leading zeros too
            }
            Collections.sort(found);
            return found;
        }
    }

    // Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
    // next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
    // too, and those digits must fit the combination. That drops nearly all of the combinations early.
    // A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
    static class Fitting {
        static final int PARTS = 4, PART_DIGITS = 15, MAX_DIGITS = PARTS * PART_DIGITS;
        static final long PART_LIMIT = power(10, PART_DIGITS);
        static final long[] UNIT = new long[PART_DIGITS]; // what one of each digit in a part is worth: 10^14 to 1

        static {
            for (int i = 0; i < PART_DIGITS; i++) UNIT[i] = power(10, PART_DIGITS - 1 - i);
        }

        final long[][] power = new long[10][PARTS];
        // One row for each digit, made once, so that the search creates no objects.
        final long[][] totals = new long[10][PARTS];
        final long[][] tops = new long[10][PARTS];
        final int[][] seenBefore = new int[11][10];
        final int[] count = new int[10];
        final List<String> found = new ArrayList<>(); // with zeros in front, so that sorting texts sorts numbers
        int length;

        // Sets result to sum + times * power.
        static void add(long[] sum, long[] power, int times, long[] result) {
            long carry = 0;
            for (int i = PARTS - 1; i >= 0; i--) {
                long value = sum[i] + power[i] * times + carry;
                carry = value / PART_LIMIT;
                result[i] = value - carry * PART_LIMIT;
            }
        }

        static int digitAt(long[] sum, int place) {
            return (int) (sum[place / PART_DIGITS] / UNIT[place % PART_DIGITS] % 10);
        }

        // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
        // how often each digit is among them, and `small` how many of them are `digit` or less.
        // The sum so far is in totals[digit].
        void fill(int digit, int places, int fixed, int small) {
            long[] total = totals[digit], top = tops[digit];
            add(total, power[digit], places, top);
            int[] seen = seenBefore[digit];
            System.arraycopy(seenBefore[digit + 1], 0, seen, 0, 10);
            int first = MAX_DIGITS - length; // the place of the first digit; those before it must stay 0
            for (; fixed < MAX_DIGITS; fixed++) {
                int d = digitAt(total, fixed);
                if (d != digitAt(top, fixed)) break;
                if (fixed < first) {
                    if (d != 0) return;
                    continue;
                }
                if (d == 0 && fixed == first && length > 1) return;
                seen[d]++;
                if (d > digit ? seen[d] > count[d] : ++small > places) return;
            }
            if (fixed == MAX_DIGITS) { // the limits are equal, and every digit fits
                found.add(Arrays.stream(total).mapToObj(part -> String.format("%015d", part)).collect(Collectors.joining()));
                return;
            }
            small -= seen[digit];
            for (int times = seen[digit]; times <= places - small; times++) {
                count[digit] = times;
                add(total, power[digit], times, totals[digit - 1]);
                fill(digit - 1, places - times, fixed, small);
            }
        }

        List<String> search(int maxLen) {
            long[] zero = new long[PARTS];
            for (long[] p : power) p[PARTS - 1] = 1;
            for (length = 1; length <= maxLen; length++) {
                for (int d = 0; d < 10; d++) add(zero, power[d], d, power[d]);
                fill(9, length, 0, 0);
            }
            Collections.sort(found);
            return found.stream().map(text -> text.replaceFirst("^0+(?=.)", "")).toList();
        }
    }

    static <T> void report(String name, IntFunction<List<T>> search, int maxLen) {
        long start = System.nanoTime();
        List<T> found = search.apply(maxLen);
        double ms = (System.nanoTime() - start) / 1e6;
        System.out.println(name + ", up to " + maxLen + " digits: " + found.size() + " found");
        System.out.println(found.stream().map(String::valueOf).collect(Collectors.joining(" ")));
        System.err.println(String.format(Locale.ROOT, "%s, up to %d digits: %.3f ms", name, maxLen, ms));
    }

    public static void main(String[] args) {
        report("Every number, by division", Main::byDivision, 6);
        report("Every number, by text", Main::byText, 6);
        report("Each combination of digits", n -> new Combinations().search(n), 6);
        report("Each combination of digits", n -> new Combinations().search(n), 15);
        report("Combinations that still fit", n -> new Fitting().search(n), 15);
        report("Combinations that still fit", n -> new Fitting().search(n), 60);
    }
}
