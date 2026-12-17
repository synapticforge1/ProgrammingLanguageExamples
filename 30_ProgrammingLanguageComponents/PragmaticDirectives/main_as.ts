// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript's directives are decorators; it has no preprocessor.
@inline
function add(a: i32, b: i32): i32 {
  return a + b;
}

@unmanaged
class Pair {
  a: i32 = 1;
  b: i32 = 2;
}

class Vec {
  x: i32;
  constructor(x: i32) {
    this.x = x;
  }
  @operator("+")
  static plus(a: Vec, b: Vec): Vec {
    return new Vec(a.x + b.x);
  }
}

@final
class Leaf {
  v: i32 = 5;
}

@lazy
const answer: i32 = 42;

console.log("@inline add(2, 3) = " + add(2, 3).toString());
console.log("@unmanaged class Pair (two i32, no header) offsetof<Pair>() = " + offsetof<Pair>().toString());
console.log("@operator(\"+\") Vec(2) + Vec(3) = " + (new Vec(2) + new Vec(3)).x.toString());
console.log("@final Leaf.v = " + new Leaf().v.toString());
console.log("@lazy answer = " + answer.toString());
