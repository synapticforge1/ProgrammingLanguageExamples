// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no closures over locals, so the partial application is a class that holds the bound function.
type Func = (a: i32) => i32;

function fs(f: Func, x: Array<i32>): Array<i32> {
  const r = new Array<i32>(x.length);
  for (let i = 0; i < x.length; i++) r[i] = f(x[i]);
  return r;
}

class FsPartial {
  constructor(public f: Func) {}
  call(x: Array<i32>): Array<i32> {
    return fs(this.f, x);
  }
}

function partial(g: Func): FsPartial {
  return new FsPartial(g);
}

function f1(a: i32): i32 {
  return a * 2;
}

function f2(a: i32): i32 {
  return a * a;
}

function show(a: Array<i32>): string {
  let s = "[";
  for (let i = 0; i < a.length; i++) {
    if (i > 0) s += ", ";
    s += a[i].toString();
  }
  return s + "]";
}

const fsf1 = partial(f1);
const fsf2 = partial(f2);
const s: Array<i32> = [1, 2, 3, 4];
console.log(show(fsf1.call(s)));
console.log(show(fsf2.call(s)));
