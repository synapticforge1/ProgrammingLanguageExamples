// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Transliterated from main_java.java (Rosetta Code has no AssemblyScript solution; AssemblyScript has no closures over locals, so closures are small classes). Task text: GFDL 1.3. See ATTRIBUTION.md.
abstract class Func {
  abstract call(x: i32): i32;
}
abstract class FuncFunc {
  abstract call(f: Func): Func;
}
abstract class RecFunc {
  abstract call(w: RecFunc): Func;
}

// Y's pieces: `x => w.o(w)(x)` and `w => f(x => w.o(w)(x))`
class SelfCall extends Func {
  constructor(private w: RecFunc) { super(); }
  call(x: i32): i32 { return this.w.call(this.w).call(x); }
}
class Rec extends RecFunc {
  constructor(private f: FuncFunc) { super(); }
  call(w: RecFunc): Func { return this.f.call(new SelfCall(w)); }
}
function Y(f: FuncFunc): Func {
  const r = new Rec(f);
  return r.call(r);
}

class FacBody extends Func {
  constructor(private f: Func) { super(); }
  call(x: i32): i32 { return x <= 1 ? 1 : x * this.f.call(x - 1); }
}
class AlmostFac extends FuncFunc {
  call(f: Func): Func { return new FacBody(f); }
}
class FibBody extends Func {
  constructor(private f: Func) { super(); }
  call(x: i32): i32 { return x <= 2 ? 1 : this.f.call(x - 1) + this.f.call(x - 2); }
}
class AlmostFib extends FuncFunc {
  call(f: Func): Func { return new FibBody(f); }
}

const fac = Y(new AlmostFac());
const fib = Y(new AlmostFib());
let a = "Factorial(1..10)   : ";
let b = "Fibonacci(1..10)   : ";
for (let i: i32 = 1; i <= 10; i++) {
  if (i > 1) { a += "  "; b += "  "; }
  a += fac.call(i).toString();
  b += fib.call(i).toString();
}
console.log(a);
console.log(b);
