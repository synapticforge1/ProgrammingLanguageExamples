// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Arrays.sort(int[]) (dual-pivot quicksort) otherwise.
import java.util.Arrays;

public class Main {
    static void builtinSort(int[] a) { Arrays.sort(a); }

    static void radixSort(int[] a, int mx) {
        int n = a.length;
        int[] src = a, dst = new int[n];
        for (int shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8) {
            int[] cnt = new int[257];
            for (int i = 0; i < n; i++) cnt[((src[i] >> shift) & 255) + 1]++;
            for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
            for (int i = 0; i < n; i++) dst[cnt[(src[i] >> shift) & 255]++] = src[i];
            int[] t = src; src = dst; dst = t;
        }
        if (src != a) System.arraycopy(src, 0, a, 0, n);
    }

    static void engineSort(int[] a) {
        int n = a.length;
        boolean isSorted = true, isRev = true;
        int mn = a[0], mx = a[0];
        for (int i = 1; i < n; i++) {
            if (a[i] < a[i - 1]) isSorted = false;
            if (a[i] > a[i - 1]) isRev = false;
            if (a[i] < mn) mn = a[i];
            if (a[i] > mx) mx = a[i];
        }
        if (isSorted) return;
        if (isRev) {
            for (int i = 0, j = n - 1; i < j; i++, j--) { int t = a[i]; a[i] = a[j]; a[j] = t; }
            return;
        }
        if ((long) mx - mn < (long) n * 5 && mn >= 0) radixSort(a, mx);
        else builtinSort(a);
    }

    static void hybridSort(int[] a) {
        int n = a.length;
        if (n < 10000) { builtinSort(a); return; }
        int f = a[0], m = a[n / 2], l = a[n - 1];
        boolean structured = (f <= m && m <= l) || (f >= m && m >= l);
        if (structured) builtinSort(a);
        else engineSort(a);
    }

    // Park-Miller "minstd": state starts at 1 for each size.
    static long seed;
    static long minstd() {
        seed = seed * 48271L % 2147483647L;
        return seed;
    }

    static int[] makeData(int scene, int size) {
        int[] d = new int[size];
        seed = 1;
        for (int i = 0; i < size; i++) {
            if (scene == 0) d[i] = 1;
            else if (scene == 1) d[i] = i;
            else if (scene == 2) d[i] = (int) (minstd() % (size + 1));
            else d[i] = size - i;
        }
        return d;
    }

    public static void main(String[] args) {
        int[] sizes = {1000, 10000, 100000, 1000000};
        String[] scenes = {"ones", "ascending", "random", "descending"};
        String[] names = {"Arrays_sort_builtin", "RADIX_ENGINE", "JAVA_HYBRID"};
        StringBuilder sb = new StringBuilder(String.format("%-20s", "Algorithm"));
        for (int s : sizes) sb.append(String.format(" %-10d", s));
        System.err.println(sb);
        for (int sc = 0; sc < 4; sc++) {
            System.err.println("\n--- Data: " + scenes[sc] + " ---");
            int[][] first = new int[4][];  // the first algorithm's result for each size
            boolean[] agree = {true, true, true, true};  // every result so far sorted and equal to the first
            for (int al = 0; al < 3; al++) {
                StringBuilder row = new StringBuilder(String.format("%-20s", names[al]));
                for (int si = 0; si < 4; si++) {
                    int n = sizes[si];
                    int[] d = makeData(sc, n);
                    long sum = 0;
                    for (int v : d) sum += v;
                    long t0 = System.nanoTime();
                    if (al == 0) builtinSort(d);
                    else if (al == 1) engineSort(d);
                    else hybridSort(d);
                    long t1 = System.nanoTime();
                    long sum2 = 0;
                    for (int i = 0; i < n; i++) { sum2 += d[i]; if (i > 0 && d[i] < d[i - 1]) agree[si] = false; }
                    if (sum != sum2) agree[si] = false;
                    if (al == 0) first[si] = d;
                    else if (!Arrays.equals(d, first[si])) agree[si] = false;
                    row.append(String.format("%-11.4f", (t1 - t0) / 1e9));
                }
                System.err.println(row);
            }
            for (int si = 0; si < 4; si++) {
                int n = sizes[si];
                if (!agree[si]) { System.out.println("MISMATCH in " + scenes[sc] + " " + n); System.exit(1); }
                long sum = 0;
                for (int v : first[si]) sum += v;
                System.out.println(String.format("%-10s %7d: sorted, sum %d, min %d, max %d", scenes[sc], n, sum, first[si][0], first[si][n - 1]));
            }
        }
        System.out.println("All sorts agree.");
    }
}
