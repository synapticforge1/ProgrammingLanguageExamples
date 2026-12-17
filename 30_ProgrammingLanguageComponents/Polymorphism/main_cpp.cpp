// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (double coordinates, a Circle radius of 1.0 by default). See ATTRIBUTION.md.
#include <cstdio>
#include <cstdlib>

class Point {
protected:
    double x, y;

public:
    Point(double x0 = 0, double y0 = 0) : x(x0), y(y0) {}
    Point(const Point &p) : x(p.x), y(p.y) {}
    virtual ~Point() {}
    const Point& operator=(const Point &p) {
        if (this != &p) {
            x = p.x;
            y = p.y;
        }
        return *this;
    }
    double getX() { return x; }
    double getY() { return y; }
    void setX(double x0) { x = x0; }
    void setY(double y0) { y = y0; }
    virtual void print() { printf("<Point x: %f y: %f>\n", x, y); }
};

class Circle: public Point {
private:
    double r;

public:
    Circle(Point p, double r0 = 1.0) : Point(p), r(r0) {}
    Circle(double x0 = 0, double y0 = 0, double r0 = 1.0) : Point(x0, y0), r(r0) {}
    virtual ~Circle() {}
    const Circle& operator=(const Circle &c) {
        if (this != &c) {
            x = c.x;
            y = c.y;
            r = c.r;
        }
        return *this;
    }
    double getR() { return r; }
    void setR(double r0) { r = r0; }
    virtual void print() { printf("<Circle x: %f y: %f radius: %f>\n", x, y, r); }
};

int main() {
    Point *list[] = {
        new Point(), new Point(3, 4), new Point(0, 4), new Point(3),
        new Circle(), new Circle(3, 4), new Circle(3, 4, 7), new Circle(0, 0, 10), new Circle(127),
    };
    for (Point *q : list) {
        q->print();
        delete q;
    }
    Point *p = new Point(1.25, 3.87);
    p->print();
    p->setX(10.81);
    p->print();
    Point *c = new Circle(*p, 21.4);
    c->print();
    c->setX(1.0);
    c->print();
    delete p;
    delete c;

    return EXIT_SUCCESS;
}
