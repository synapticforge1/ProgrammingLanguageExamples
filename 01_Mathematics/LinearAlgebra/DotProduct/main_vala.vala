// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int dotp (int[] a, int[] b) {
    assert (a.length == b.length);
    int sum = 0;
    for (int i = 0; i < a.length; i++) {
        sum += a[i] * b[i];
    }
    return sum;
}

void main () {
    int[] a = { 1, 3, -5 };
    int[] b = { 4, -2, -1 };
    print ("%d\n", dotp (a, b));
}
