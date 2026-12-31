// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
public class Main {
    static void nsieve(int n) {
        int count = 0;
        boolean[] flags = new boolean[n];
        for (int i = 2; i < n; i++) {
            if (!flags[i]) {
                count++;
                for (int j = i << 1; j < n; j += i) flags[j] = true;
            }
        }
        System.out.println(String.format("Primes up to %8d %8d", n, count));
    }

    public static void main(String[] args) {
        int n = args.length > 0 ? Integer.parseInt(args[0]) : 4;
        for (int i = 0; i < 3; i++) nsieve(10000 << (n - i));
    }
}
