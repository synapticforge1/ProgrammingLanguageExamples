// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (double coordinates, printing) with a class Main added (first, as the single-file launcher runs the first class). See ATTRIBUTION.md.
import java.util.Locale;

public class Main {
  public static void main(String args[]) {
    Point[] list = {
      new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
      new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
    };
    for (Point q : list) q.print();
    Point p = new Point(1.25, 3.87);
    p.print();
    p.setX(10.81);
    p.print();
    Point c = new Circle(p, 21.4);
    c.print();
    c.setX(1.0);
    c.print();
  }
}

class Point {
   protected double x, y;
   public Point() { this(0); }
   public Point(double x) { this(x, 0); }
   public Point(double x, double y) { this.x = x; this.y = y; }
   public Point(Point p) { this(p.x, p.y); }
   public double getX() { return this.x; }
   public double getY() { return this.y; }
   public void setX(double x) { this.x = x; }
   public void setY(double y) { this.y = y; }
   public void print() { System.out.println(String.format(Locale.ROOT, "<Point x: %f y: %f>", this.x, this.y)); }
}

class Circle extends Point {
   private double r;
   public Circle(Point p) { this(p, 1); }
   public Circle(Point p, double r) { super(p); this.r = r; }
   public Circle() { this(0); }
   public Circle(double x) { this(x, 0); }
   public Circle(double x, double y) { this(x, y, 1); }
   public Circle(double x, double y, double r) { super(x, y); this.r = r; }
   public Circle(Circle c) { this(c.x, c.y, c.r); }
   public double getR() { return this.r; }
   public void setR(double r) { this.r = r; }
   public void print() { System.out.println(String.format(Locale.ROOT, "<Circle x: %f y: %f radius: %f>", this.x, this.y, this.r)); }
}
