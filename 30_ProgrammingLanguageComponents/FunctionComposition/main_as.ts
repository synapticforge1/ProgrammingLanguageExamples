// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); AssemblyScript closures cannot capture locals, so compose returns an object holding f and g. Task text: GFDL 1.3. See ATTRIBUTION.md.
type RealFn = (x: f64) => f64;

// compose (<<<) :: (b -> c) -> (a -> b) -> a -> c
// Right to left function composition.
class Composed {
  constructor(public g: RealFn, public f: RealFn) {}
  call(x: f64): f64 {
    const g = this.g;
    const f = this.f;
    return g(f(x));
  }
}

function compose(g: RealFn, f: RealFn): Composed {
  return new Composed(g, f);
}

function sin(x: f64): f64 { return Math.sin(x); }
function asin(x: f64): f64 { return Math.asin(x); }
function cos(x: f64): f64 { return Math.cos(x); }
function acos(x: f64): f64 { return Math.acos(x); }
function cube(x: f64): f64 { return Math.pow(x, 3.0); }
function cuberoot(x: f64): f64 { return Math.pow(x, 1.0 / 3.0); }

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
function r14(x: f64): f64 {
  let s: f64 = 1.0;
  while (x * s < 1.0e13) s *= 10.0;
  while (x * s >= 1.0e14) s /= 10.0;
  const v = x * s;
  let n = Math.floor(v);
  const d = v - n;
  if (d > 0.5 || (d == 0.5 && n % 2.0 == 1.0)) n += 1.0;
  return n / s;
}

const a = r14(compose(sin, asin).call(0.5));
const b = r14(compose(cos, acos).call(0.5));
const c = r14(compose(cube, cuberoot).call(0.5));
console.log("[" + a.toString() + ", " + b.toString() + ", " + c.toString() + "]");
