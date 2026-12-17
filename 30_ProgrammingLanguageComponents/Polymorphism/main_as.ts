// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// asc has no toFixed: fixed6 prints a value with 6 decimals from the value scaled to millionths.
function fixed6(v: f64): string {
  const scaled = <i64>Math.round(v * 1000000.0);
  const whole = scaled / 1000000;
  let frac = (scaled % 1000000).toString();
  while (frac.length < 6) {
    frac = "0" + frac;
  }
  return whole.toString() + "." + frac;
}

class Point {
  x: f64;
  y: f64;
  constructor(x: f64 = 0, y: f64 = 0) {
    this.x = x;
    this.y = y;
  }
  getX(): f64 { return this.x; }
  getY(): f64 { return this.y; }
  setX(x: f64): void { this.x = x; }
  setY(y: f64): void { this.y = y; }
  print(): void {
    console.log("<Point x: " + fixed6(this.x) + " y: " + fixed6(this.y) + ">");
  }
}

class Circle extends Point {
  radius: f64;
  constructor(x: f64 = 0, y: f64 = 0, radius: f64 = 1) {
    super(x, y);
    this.radius = radius;
  }
  getR(): f64 { return this.radius; }
  setR(r: f64): void { this.radius = r; }
  print(): void {
    console.log("<Circle x: " + fixed6(this.x) + " y: " + fixed6(this.y) + " radius: " + fixed6(this.radius) + ">");
  }
}

const list: Point[] = [
  new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
  new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
];
for (let i = 0; i < list.length; i++) list[i].print();
const p = new Point(1.25, 3.87);
p.print();
p.setX(10.81);
p.print();
const c: Point = new Circle(p.x, p.y, 21.4);
c.print();
c.setX(1.0);
c.print();
