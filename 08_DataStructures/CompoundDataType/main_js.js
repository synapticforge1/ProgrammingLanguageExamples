// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
//using ES6 class syntax
class Point {
  constructor(x, y) {
    this.x = x;
    this.y = y;
  }
}
const point = new Point(1.0, 2.5);
console.log(`x=${point.x.toFixed(1)}, y=${point.y.toFixed(1)}`);
