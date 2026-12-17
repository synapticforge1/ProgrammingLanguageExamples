// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Transliterated from main_java.java (Rosetta Code has no Vala solution; Vala closures that call themselves through a field crash, so the closures are small classes). Task text: GFDL 1.3. See ATTRIBUTION.md.
abstract class Func : Object {
    public abstract int call (int x);
}
abstract class FuncFunc : Object {
    public abstract Func call (Func f);
}
abstract class RecFunc : Object {
    public abstract Func call (RecFunc w);
}

// Y's pieces: x => w.o(w)(x), and w => f(x => w.o(w)(x))
class SelfCall : Func {
    private RecFunc w;
    public SelfCall (RecFunc w) { this.w = w; }
    public override int call (int x) { return w.call (w).call (x); }
}
class Rec : RecFunc {
    private FuncFunc f;
    public Rec (FuncFunc f) { this.f = f; }
    public override Func call (RecFunc w) { return f.call (new SelfCall (w)); }
}
Func Y (FuncFunc f) {
    var r = new Rec (f);
    return r.call (r);
}

class FacBody : Func {
    private Func f;
    public FacBody (Func f) { this.f = f; }
    public override int call (int x) { return x <= 1 ? 1 : x * f.call (x - 1); }
}
class AlmostFac : FuncFunc {
    public override Func call (Func f) { return new FacBody (f); }
}
class FibBody : Func {
    private Func f;
    public FibBody (Func f) { this.f = f; }
    public override int call (int x) { return x <= 2 ? 1 : f.call (x - 1) + f.call (x - 2); }
}
class AlmostFib : FuncFunc {
    public override Func call (Func f) { return new FibBody (f); }
}

void main () {
    var fac = Y (new AlmostFac ());
    var fib = Y (new AlmostFib ());
    var sb = new StringBuilder ("Factorial(1..10)   : ");
    var sb2 = new StringBuilder ("Fibonacci(1..10)   : ");
    for (int i = 1; i <= 10; i++) {
        if (i > 1) { sb.append ("  "); sb2.append ("  "); }
        sb.append (fac.call (i).to_string ());
        sb2.append (fib.call (i).to_string ());
    }
    print ("%s\n%s\n", sb.str, sb2.str);
}
