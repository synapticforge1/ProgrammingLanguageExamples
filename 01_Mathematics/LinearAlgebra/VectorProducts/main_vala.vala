// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int[] crossp (int[] a, int[] b) {
    assert (a.length == 3 && b.length == 3);
    return { a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] };
}

int dotp (int[] a, int[] b) {
    assert (a.length == b.length);
    int sum = 0;
    for (int i = 0; i < a.length; i++) {
        sum += a[i] * b[i];
    }
    return sum;
}

int scalartriplep (int[] a, int[] b, int[] c) {
    return dotp (a, crossp (b, c));
}

int[] vectortriplep (int[] a, int[] b, int[] c) {
    return crossp (a, crossp (b, c));
}

string show (int[] v) {
    return "(%d, %d, %d)".printf (v[0], v[1], v[2]);
}

void main () {
    int[] a = { 3, 4, 5 };
    int[] b = { 4, 3, 5 };
    int[] c = { -5, -12, -13 };
    print ("a = %s;  b = %s;  c = %s\n", show (a), show (b), show (c));
    print ("a . b = %d\n", dotp (a, b));
    print ("a x b = %s\n", show (crossp (a, b)));
    print ("a . (b x c) = %d\n", scalartriplep (a, b, c));
    print ("a x (b x c) = %s\n", show (vectortriplep (a, b, c)));
}
