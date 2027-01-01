// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point {
  x: number;
  y: number;

  constructor(x: number = 0, y: number = 0) {
    this.x = x;
    this.y = y;
  }
  getX(): number { return this.x; }
  getY(): number { return this.y; }
  setX(x: number): void { this.x = x; }
  setY(y: number): void { this.y = y; }
  print(): void {
    console.log(`<Point x: ${this.x.toFixed(6)} y: ${this.y.toFixed(6)}>`);
  }
}

class Circle extends Point {
  radius: number;

  constructor(x: number = 0, y: number = 0, radius: number = 1) {
    super(x, y);
    this.radius = radius;
  }
  static fromPoint(p: Point, radius: number = 1): Circle {
    return new Circle(p.x, p.y, radius);
  }
  getR(): number { return this.radius; }
  setR(r: number): void { this.radius = r; }
  print(): void {
    console.log(`<Circle x: ${this.x.toFixed(6)} y: ${this.y.toFixed(6)} radius: ${this.radius.toFixed(6)}>`);
  }
}

const list: Point[] = [
  new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
  new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
];
for (const q of list) q.print();
const p = new Point(1.25, 3.87);
p.print();
p.setX(10.81);
p.print();
const c: Point = Circle.fromPoint(p, 21.4);
c.print();
c.setX(1.0);
c.print();
