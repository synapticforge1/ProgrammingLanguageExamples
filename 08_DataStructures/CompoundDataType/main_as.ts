// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point<T> {
  x: T;
  y: T;

  constructor(x: T, y: T) {
    this.x = x;
    this.y = y;
  }
}

const p = new Point<f64>(1.0, 2.5);
console.log("x=" + p.x.toString() + ", y=" + p.y.toString());
