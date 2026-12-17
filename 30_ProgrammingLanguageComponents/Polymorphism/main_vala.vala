// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
public class Point : Object {
    protected double x;
    protected double y;

    public Point (double x = 0, double y = 0) {
        this.x = x;
        this.y = y;
    }

    public Point.copy (Point p) {
        this (p.x, p.y);
    }

    public double get_x () { return x; }
    public double get_y () { return y; }
    public void set_x (double x) { this.x = x; }
    public void set_y (double y) { this.y = y; }

    public virtual void print_it () {
        print ("<Point x: %f y: %f>\n", x, y);
    }
}

public class Circle : Point {
    private double r;

    public Circle (double x = 0, double y = 0, double r = 1) {
        base (x, y);
        this.r = r;
    }

    public Circle.from_point (Point p, double r = 1) {
        base (p.get_x (), p.get_y ());
        this.r = r;
    }

    public double get_r () { return r; }
    public void set_r (double r) { this.r = r; }

    public override void print_it () {
        print ("<Circle x: %f y: %f radius: %f>\n", x, y, r);
    }
}

void main () {
    Point[] list = {
        new Point (), new Point (3, 4), new Point (0, 4), new Point (3),
        new Circle (), new Circle (3, 4), new Circle (3, 4, 7), new Circle (0, 0, 10), new Circle (127)
    };
    foreach (var q in list) {
        q.print_it ();
    }
    var p = new Point (1.25, 3.87);
    p.print_it ();
    p.set_x (10.81);
    p.print_it ();
    Point c = new Circle.from_point (p, 21.4);
    c.print_it ();
    c.set_x (1.0);
    c.print_it ();
}
