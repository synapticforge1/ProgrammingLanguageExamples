// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code Java solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Main {
    static class Narcissistics {
        int maxLen;
        long[] power = new long[10];
        long[] dsum;
        int[] count = new int[10];
        int len = 0;
        List<Long> results = new ArrayList<>();

        Narcissistics(int maxLen) {
            this.maxLen = maxLen;
            this.dsum = new long[maxLen + 1];
        }

        void checkPerm() {
            int[] out = new int[10];
            String s = Long.toString(dsum[0]);
            for (char d : s.toCharArray()) {
                int c = d - '0';
                out[c] += 1;
                if (out[c] > count[c]) return;
            }
            if (s.length() == len) results.add(dsum[0]);
        }

        void narc2(int pos, int d) {
            if (pos == 0) {
                checkPerm();
                return;
            }
            while (true) {
                dsum[pos - 1] = dsum[pos] + power[d];
                count[d] += 1;
                narc2(pos - 1, d);
                count[d] -= 1;
                if (d == 0) break;
                d -= 1;
            }
        }

        void show(int n) {
            len = n;
            results.clear();
            for (int i = 0; i < power.length; i++) {
                long p = 1;
                for (int j = 0; j < n; j++) p *= i;
                power[i] = p;
            }
            dsum[n] = 0;
            narc2(n, 9);
            Collections.sort(results);
            StringBuilder output = new StringBuilder("length " + n + ": ");
            for (long r : results) output.append(r).append(" ");
            System.out.println(output);
        }
    }

    public static void main(String[] args) {
        Narcissistics narc = new Narcissistics(8);
        for (int i = 1; i <= narc.maxLen; i++) narc.show(i);
    }
}
