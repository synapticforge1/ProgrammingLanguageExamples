// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module partial_function_application;
import std::io;

alias Func = fn int(int);

// A partially applied fs: f is bound, the sequence is still to come.
struct FsPartial {
    Func f;
}

fn FsPartial partial(Func g) => { .f = g };

fn void fs(Func f, int[] x, int[] out) {
    foreach (i, a : x) out[i] = f(a);
}

fn void FsPartial.call(self, int[] x, int[] out) => fs(self.f, x, out);

fn int f1(int a) => a * 2;
fn int f2(int a) => a * a;

fn void show(int[] a) {
    io::print("[");
    foreach (i, v : a) {
        if (i > 0) io::print(", ");
        io::printf("%d", v);
    }
    io::printn("]");
}

fn void main() {
    FsPartial fsf1 = partial(&f1);
    FsPartial fsf2 = partial(&f2);
    int[4] s = { 1, 2, 3, 4 };
    int[4] r;
    fsf1.call(&s, &r);
    show(&r);
    fsf2.call(&s, &r);
    show(&r);
}
