// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// C3 has no closures: a function value carries a pointer to itself, as in the C version.
alias FuncFn = fn long(Func*, long);
struct Func {
    FuncFn fnp;
    Func* self;
}

fn long call(Func* f, long n) {
    return f.fnp(f, n);
}

fn Func* y_comb(Func* g, FuncFn f) {
    g.fnp = f;
    g.self = g;
    return g;
}

fn long fac(Func* self, long n) {
    if (n > 1) { return n * call(self.self, n - 1); }
    return 1;
}

fn long fib(Func* self, long n) {
    if (n > 2) { return call(self.self, n - 1) + call(self.self, n - 2); }
    return 1;
}

fn void main() {
    Func slot;
    Func* f = y_comb(&slot, &fac);
    io::print("Factorial(1..10)   : ");
    for (long i = 1; i <= 10; i++) {
        if (i > 1) { io::print("  "); }
        io::printf("%d", call(f, i));
    }
    f = y_comb(&slot, &fib);
    io::print("\nFibonacci(1..10)   : ");
    for (long i = 1; i <= 10; i++) {
        if (i > 1) { io::print("  "); }
        io::printf("%d", call(f, i));
    }
    io::printn("");
}
