// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no classes: a Circle embeds its Point with inline, and each object holds a pointer to its print function.
module main;
import std::io;

alias PrintFn = fn void(Point*);

struct Point
{
    PrintFn print;   // virtual
    double x;
    double y;
}

struct Circle
{
    inline Point point;
    double r;
}

fn void print_point(Point* p)
{
    io::printfn("<Point x: %.6f y: %.6f>", p.x, p.y);
}

fn void print_circle(Point* p)
{
    Circle* c = (Circle*)p;
    io::printfn("<Circle x: %.6f y: %.6f radius: %.6f>", c.x, c.y, c.r);
}

fn Point new_point(double x, double y) => { .print = &print_point, .x = x, .y = y };
fn Circle new_circle(double x, double y, double r) => { .point = { .print = &print_circle, .x = x, .y = y }, .r = r };

fn void main()
{
    Point p0 = new_point(0, 0);
    Point p1 = new_point(3, 4);
    Point p2 = new_point(0, 4);
    Point p3 = new_point(3, 0);
    Circle c0 = new_circle(0, 0, 1);
    Circle c1 = new_circle(3, 4, 1);
    Circle c2 = new_circle(3, 4, 7);
    Circle c3 = new_circle(0, 0, 10);
    Circle c4 = new_circle(127, 0, 1);
    Point*[9] list = { &p0, &p1, &p2, &p3, &c0.point, &c1.point, &c2.point, &c3.point, &c4.point };
    foreach (q : list) q.print(q);

    Point p = new_point(1.25, 3.87);
    p.print(&p);
    p.x = 10.81;
    p.print(&p);
    Circle c = new_circle(p.x, p.y, 21.4);
    c.print(&c.point);
    c.x = 1.0;
    c.print(&c.point);
}
