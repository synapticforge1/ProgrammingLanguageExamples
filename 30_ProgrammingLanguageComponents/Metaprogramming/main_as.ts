// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no macros. It has compile-time built-ins (isInteger<T>(), sizeof<T>(), nameof<T>()), the
// @inline decorator and @operator overloads; each generic function is compiled once per type it is used with.
@inline function twice<T>(x: T): T { return x + x; }

function describe<T>(x: T): string {
  if (isFloat<T>()) return nameof<T>() + " is floating point, " + sizeof<T>().toString() + " bytes";
  if (isInteger<T>()) return nameof<T>() + " is an integer, " + sizeof<T>().toString() + " bytes";
  return nameof<T>() + " is something else";
}

class Vec {
  constructor(public x: i32, public y: i32) {}
  @operator("+") static add(a: Vec, b: Vec): Vec { return new Vec(a.x + b.x, a.y + b.y); }
}

console.log(twice<i32>(21).toString());
console.log(describe<i32>(1));
console.log(describe<f64>(1.5));
console.log(describe<i64>(1));
const v = new Vec(1, 2) + new Vec(10, 20);
console.log(v.x.toString() + "," + v.y.toString());
