// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code Java solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import java.util.*;
import java.util.function.IntFunction;

public class Main {
    static final int MAXN = 7;

    // All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
    static void permute(String s, boolean[] used, StringBuilder cur, List<String> out) {
        if (cur.length() == s.length()) {
            out.add(cur.toString());
            return;
        }
        for (int i = 0; i < s.length(); i++) {
            if (used[i]) continue;
            used[i] = true;
            cur.append(s.charAt(i));
            permute(s, used, cur, out);
            cur.setLength(cur.length() - 1);
            used[i] = false;
        }
    }

    static List<String> permutations(String s) {
        List<String> out = new ArrayList<>();
        permute(s, new boolean[s.length()], new StringBuilder(), out);
        return out;
    }

    static String allChars(int n) { return "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(0, n); }

    static void check(String sp, List<String> allperms) {
        for (String p : allperms)
            if (!sp.contains(p)) throw new IllegalStateException("Not every permutation is in the superpermutation");
    }

    // Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
    static String sPerm0(int n) {
        List<String> allperms = permutations(allChars(n));
        StringBuilder sp = new StringBuilder(allperms.get(0));
        Set<String> tofind = new HashSet<>(allperms.subList(1, allperms.size()));
        while (!tofind.isEmpty()) {
            boolean done = false;
            for (int skip = 1; skip < n && !done; skip++) {
                String tail = sp.substring(sp.length() - n).substring(0, skip);
                for (String trialAdd : permutations(tail)) {
                    String trialPerm = (sp.toString() + trialAdd).substring(sp.length() + trialAdd.length() - n);
                    if (tofind.contains(trialPerm)) {
                        sp.append(trialAdd);
                        tofind.remove(trialPerm);
                        done = true;
                        break;
                    }
                }
            }
            if (!done) throw new IllegalStateException("no progress");
        }
        check(sp.toString(), allperms);
        return sp.toString();
    }

    // Concatenate all perms, last to first, if not already part of the concatenation.
    static String sPerm1(int n) {
        List<String> allperms = permutations(allChars(n));
        Collections.sort(allperms);
        StringBuilder sp = new StringBuilder();
        for (int i = allperms.size() - 1; i >= 0; i--)
            if (sp.indexOf(allperms.get(i)) < 0) sp.append(allperms.get(i));
        check(sp.toString(), allperms);
        return sp.toString();
    }

    // Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
    static String sPerm2(int n) {
        List<String> allperms = permutations(allChars(n));
        Collections.sort(allperms);
        StringBuilder sp = new StringBuilder();
        int lo = 0, hi = allperms.size(); // perms[lo, hi) remain
        while (lo < hi) {
            String a = allperms.get(lo++);
            if (sp.indexOf(a) < 0) sp.append(a);
            if (lo < hi) {
                String b = allperms.get(--hi);
                if (sp.indexOf(b) < 0) sp.append(b);
            }
        }
        check(sp.toString(), allperms);
        return sp.toString();
    }

    // First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
    static String sPerm3(int n, int sign) {
        List<String> allperms = permutations(allChars(n));
        Collections.sort(allperms);
        List<String> perms = new ArrayList<>(allperms);
        StringBuilder sp = new StringBuilder();
        while (!perms.isEmpty()) {
            String lastn = sp.length() < n ? sp.toString() : sp.substring(sp.length() - n);
            int best = 0, bestVal = Integer.MIN_VALUE;
            for (int i = 0; i < perms.size(); i++) {
                String p = perms.get(i);
                int score = 0;
                for (int j = 0; j < p.length() && j < lastn.length(); j++)
                    if (p.charAt(j) == lastn.charAt(j)) score++;
                if (sign * score > bestVal) { bestVal = sign * score; best = i; }
            }
            String nxt = perms.remove(best);
            if (sp.indexOf(nxt) < 0) sp.append(nxt);
        }
        check(sp.toString(), allperms);
        return sp.toString();
    }

    static String sPerm3Max(int n) { return sPerm3(n, 1); }
    static String sPerm3Min(int n) { return sPerm3(n, -1); }

    record Algo(String name, String doc, IntFunction<String> func) {}

    public static void main(String[] args) {
        List<Algo> algos = new ArrayList<>(List.of(
            new Algo("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", Main::sPerm0),
            new Algo("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", Main::sPerm1),
            new Algo("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", Main::sPerm2),
            new Algo("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", Main::sPerm3Max),
            new Algo("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", Main::sPerm3Min)));
        long[] longest = new long[MAXN + 1];
        long f = 1;
        for (int n = 0; n <= MAXN; n++) {
            if (n > 0) f *= n;
            longest[n] = f * n;
        }

        System.out.println("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
        Map<String, Double> weights = new HashMap<>();
        Map<String, Double> runtimes = new HashMap<>();
        for (Algo a : algos) {
            System.out.printf("%n###%n### %s%n###%n", a.name());
            System.out.printf("%n%s%n%n", a.doc());
            double weight = 1.0, runtime = 0.0;
            for (int n = 1; n <= MAXN; n++) {
                long start = System.nanoTime();
                int len = a.func().apply(n).length();
                runtime += (System.nanoTime() - start) / 1e9;
                double r = (double) len / (double) longest[n];
                double wt = r * r;
                System.out.printf("  For N=%d: SP length %5d Max: %5d Weight: %5.2f%n", n, len, longest[n], wt);
                weight *= wt;
            }
            weight = 1.0 / Math.pow(weight, 1.0 / MAXN);
            System.out.printf("%29s Overall Weight: %5.2f%n", "", weight);
            weights.put(a.name(), weight);
            System.err.printf("  %s: %.1f seconds%n", a.name(), runtime);
            runtimes.put(a.name(), runtime);
        }

        System.out.printf("%n###%n### Algorithms ordered by shortest superpermutations first%n###%n");
        algos.sort((x, y) -> Double.compare(weights.get(y.name()), weights.get(x.name())));
        for (Algo a : algos) System.out.printf("%12s (%.3f)%n", a.name(), weights.get(a.name()));

        System.err.printf("%n###%n### Algorithms ordered by shortest runtime first%n###%n");
        algos.sort((x, y) -> Double.compare(runtimes.get(x.name()), runtimes.get(y.name())));
        for (Algo a : algos) System.err.printf("%12s (%.3f)%n", a.name(), runtimes.get(a.name()));
    }
}
