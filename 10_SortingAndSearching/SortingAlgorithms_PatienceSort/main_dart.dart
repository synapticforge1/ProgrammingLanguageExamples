// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void patience_sort(List<int> a, int n) {
    List<int> piles = List.filled(n * n, 0);
    List<int> cnt = List.filled(n, 0);
    int np = 0;
    int i = 0;
    while (i < n) {
        final int x = a[i];
        int p = 0;
        while ((p < np) && (piles[((p * n) + cnt[p]) - 1] < x)) {
            p = p + 1;
        }
        piles[(p * n) + cnt[p]] = x;
        cnt[p] = cnt[p] + 1;
        if (p == np) {
            np = np + 1;
        }
        i = i + 1;
    }
    i = 0;
    while (i < n) {
        int best = -1;
        int q = 0;
        while (q < np) {
            if ((cnt[q] > 0) && ((best < 0) || (piles[((q * n) + cnt[q]) - 1] < piles[((best * n) + cnt[best]) - 1]))) {
                best = q;
            }
            q = q + 1;
        }
        a[i] = piles[((best * n) + cnt[best]) - 1];
        cnt[best] = cnt[best] - 1;
        i = i + 1;
    }
}

void main() {
  List<int> a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  int n = a.length;
  print(a.join(' '));
  patience_sort(a, n);
  print(a.join(' '));
}
