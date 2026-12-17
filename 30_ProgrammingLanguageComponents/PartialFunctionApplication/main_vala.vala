// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
delegate int IntFunc(int a);
delegate int[] SeqFunc(int[] x);
delegate int[] FsFunc(IntFunc f, int[] x);

SeqFunc partial(FsFunc f, IntFunc g) {
    return (x) => { return f(g, x); };
}

int[] fs(IntFunc f, int[] x) {
    var r = new int[x.length];
    for (int i = 0; i < x.length; i++) r[i] = f(x[i]);
    return r;
}

string show(int[] a) {
    var sb = new StringBuilder("[");
    for (int i = 0; i < a.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append(a[i].to_string());
    }
    sb.append("]");
    return sb.str;
}

void main() {
    var fsf1 = partial(fs, (a) => a * 2);
    var fsf2 = partial(fs, (a) => a * a);
    int[] s = { 1, 2, 3, 4 };
    print("%s\n", show(fsf1(s)));
    print("%s\n", show(fsf2(s)));
}
