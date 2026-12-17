// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (double coordinates, a print method, a Circle radius of 1.0 by default). See ATTRIBUTION.md.
import std.stdio: writefln;

class Point {
    protected double x, y;
    this(double x_=0, double y_=0) { x = x_; y = y_; }
    this(Point p_) { x = p_.getX(); y = p_.getY(); }
    double getX() { return x; }
    void setX(double x_) { this.x = x_; }
    double getY() { return y; }
    void setY(double y_) { this.y = y_; }
    void print() { writefln("<Point x: %f y: %f>", x, y); }
}

class Circle : Point {
    private double r;
    this(double x_=0, double y_=0, double r_=1) {
        super(x_, y_);
        r = r_;
    }
    this(Point p, double r_=1) {
        super(p);
        r = r_;
    }
    this(Circle c_) {
        super(c_.getX(), c_.getY());
        r = c_.getR();
    }
    double getR() { return r; }
    void setR(double r0) { this.r = r0; }
    override void print() { writefln("<Circle x: %f y: %f radius: %f>", x, y, r); }
}

void main() {
    Point[] list = [
        new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
        new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
    ];
    foreach (q; list) q.print();
    auto p = new Point(1.25, 3.87);
    p.print();
    p.setX(10.81);
    p.print();
    Point c = new Circle(p, 21.4);
    c.print();
    c.setX(1.0);
    c.print();
}
