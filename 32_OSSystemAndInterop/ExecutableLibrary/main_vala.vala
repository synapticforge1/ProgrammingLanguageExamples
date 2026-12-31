// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.

// ---- the library ----
// Fills seq (a caller-supplied buffer) with the sequence and returns its length.
int hailstone (int64 n, int64[] seq) {
    int len = 0;
    seq[len++] = n;
    while (n > 1) {
        n = (n & 1) == 1 ? 3 * n + 1 : n / 2;
        seq[len++] = n;
    }
    return len;
}

string list (int64[] a, int from, int count) {
    var sb = new StringBuilder ("[");
    for (int i = 0; i < count; i++)
        sb.append_printf ("%s%" + int64.FORMAT, i == 0 ? "" : ", ", a[from + i]);
    sb.append ("]");
    return sb.str;
}

// The library's own demo.
void library_main () {
    int64[] buf = new int64[1000];
    int len = hailstone (27, buf);
    print ("hailstone(27) has %d elements, starts with %s and ends with %s.\n", len, list (buf, 0, 4), list (buf, len - 4, 4));

    int max_len = 0;
    int max_n = 0;
    for (int i = 1; i < 100000; i++) {
        len = hailstone (i, buf);
        if (len > max_len) {
            max_len = len;
            max_n = i;
        }
    }
    print ("Maximum length %d was found for hailstone(%d) for numbers <100,000\n", max_len, max_n);
}

// ---- the client ----
void main () {
    library_main ();

    int upto = 100000;
    int64[] buf = new int64[1000];
    int[] freq = new int[1000];
    for (int n = 1; n < upto; n++) {
        // Note (Vala 0.56): freq[hailstone (n, buf)]++ would call hailstone twice, so it is called first.
        int len = hailstone (n, buf);
        freq[len]++;
    }
    int best_len = 0;
    int best = 0;
    for (int k = 0; k < 1000; k++) {
        if (freq[k] > best) {
            best = freq[k];
            best_len = k;
        }
    }
    print ("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<%d, is %d. It occurs %d times.\n", upto, best_len, best);
}
