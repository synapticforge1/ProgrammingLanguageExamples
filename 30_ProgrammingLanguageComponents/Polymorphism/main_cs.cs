// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (double coordinates, printing, top-level statements). See ATTRIBUTION.md.
using System;
using System.Globalization;

Point[] list = {
  new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
  new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
};
foreach (Point q in list) q.print();
Point p = new Point(1.25, 3.87);
p.print();
p.X = 10.81;
p.print();
Point c = new Circle(p, 21.4);
c.print();
c.X = 1.0;
c.print();

class Point
{
  protected double x, y;
  public Point() : this(0) {}
  public Point(double x) : this(x,0) {}
  public Point(double x, double y) { this.x = x; this.y = y; }
  public double X { get { return x; } set { x = value; } }
  public double Y { get { return y; } set { y = value; } }
  public virtual void print() { Console.WriteLine(string.Format(CultureInfo.InvariantCulture, "<Point x: {0:F6} y: {1:F6}>", x, y)); }
}

class Circle : Point
{
  private double r;
  public Circle(Point p) : this(p,1) { }
  public Circle(Point p, double r) : base(p.X, p.Y) { this.r = r; }
  public Circle() : this(0) { }
  public Circle(double x) : this(x,0) { }
  public Circle(double x, double y) : this(x,y,1) { }
  public Circle(double x, double y, double r) : base(x,y) { this.r = r; }
  public double R { get { return r; } set { r = value; } }
  public override void print() { Console.WriteLine(string.Format(CultureInfo.InvariantCulture, "<Circle x: {0:F6} y: {1:F6} radius: {2:F6}>", x, y, r)); }
}
