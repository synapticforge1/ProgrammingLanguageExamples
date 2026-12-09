// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the single-file launcher (no Apache commons-lang3 ArrayUtils available; local indexOf helper). See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.BitSet;
import java.util.List;

public class Main {

    public static void main(String[] args) {
        final String[][] MNs = {
            {"the cat sat on the mat", "mat cat"}, {"the cat sat on the mat", "cat mat"},
            {"ABCABCABC", "CACA"}, {"ABCABDABE", "EADA"}, {"AB", "B"}, {"AB", "BA"}, {"ABBA", "BA"},
            {"", ""}, {"A", "A"}, {"AB", ""}, {"ABBA", "AB"}, {"ABAB", "AB"}, {"ABAB", "BABA"},
            {"ABCCBA", "ACAC"}, {"ABCCBA", "CACA"}};

        for (String[] a : MNs) {
            String[] m = toks(a[0]), n = toks(a[1]);
            String left = "'" + String.join(" ", m) + "'";
            String right = "'" + String.join(" ", n) + "'";
            String[] r = orderDisjointItems2(m, n);
            System.out.println(String.format("Data M: %-24s Order N: %-9s -> M' '%s'", left, right, String.join(" ", r)));
        }
    }

    // whitespace-separated words if the text has a space, else single characters
    static String[] toks(String s) {
        List<String> r = new ArrayList<>();
        if (s.contains(" ")) {
            for (String w : s.split(" ")) if (!w.isEmpty()) r.add(w);
        } else {
            for (char c : s.toCharArray()) r.add(String.valueOf(c));
        }
        return r.toArray(new String[0]);
    }

    // stand-in for org.apache.commons.lang3.ArrayUtils.indexOf(array, value, startIndex)
    static int indexOf(String[] a, String v, int start) {
        for (int i = Math.max(start, 0); i < a.length; i++)
            if (a[i] != null && a[i].equals(v)) return i;
        return -1;
    }

    static int indexOf(String[] a, String v) {
        return indexOf(a, v, 0);
    }

    // if input items cannot be null
    static String[] orderDisjointItems(String[] m, String[] n) {
        for (String e : n) {
            int idx = indexOf(m, e);
            if (idx != -1)
                m[idx] = null;
        }
        for (int i = 0, j = 0; i < m.length; i++) {
            if (m[i] == null)
                m[i] = n[j++];
        }
        return m;
    }

    // otherwise
    static String[] orderDisjointItems2(String[] m, String[] n) {
        BitSet bitSet = new BitSet(m.length);
        for (String e : n) {
            int idx = -1;
            do {
                idx = indexOf(m, e, idx + 1);
            } while (idx != -1 && bitSet.get(idx));
            if (idx != -1)
                bitSet.set(idx);
        }
        for (int i = 0, j = 0; i < m.length; i++) {
            if (bitSet.get(i))
                m[i] = n[j++];
        }
        return m;
    }
}
