// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (Polymorphism_c.c), adapted to the shared test data. See ATTRIBUTION.md.
// The old copy did not compile as C17 (no includes, missing returns, the Circle union trick): fixed, and doubles with a Circle that embeds its Point.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct Point Point;
struct Point
{
  double x;
  double y;
  void (*dtor)(Point*);   /* virtual */
  void (*print)(Point*);  /* virtual */
};

void Point_print(Point* pthis);
void Point_dtor(Point* pthis) { (void)pthis; }

Point* Point_new2(double x0, double y0)
{
  Point* pthis = malloc( sizeof( Point ) );
  pthis->x = x0;
  pthis->y = y0;
  pthis->dtor  = Point_dtor;
  pthis->print = Point_print;
  return pthis;
}

Point* Point_new0() { return Point_new2(0.0, 0.0); }

void Point_delete(Point** pthis)
{
  if(pthis && *pthis)
  {
    (*pthis)->dtor(*pthis);
    free(*pthis); *pthis = NULL;
  }
}

Point* Point_copy(Point* p)
{
  Point* pthis = malloc( sizeof( Point ) );
  memcpy(pthis, p, sizeof( Point ) );
  return pthis;
}

double Point_getX(Point* pthis) { return pthis->x; }
double Point_getY(Point* pthis) { return pthis->y; }
void Point_setX(Point* pthis, double x0) { pthis->x = x0; }
void Point_setY(Point* pthis, double y0) { pthis->y = y0; }
void Point_print(Point* pthis) { printf("<Point x: %f y: %f>\n", pthis->x, pthis->y); }

// A Circle starts with its Point, so a Circle* can be used as a Point*.
typedef struct Circle
{
  Point point;
  double r;
} Circle;

void Circle_print(Point* pthis);
void Circle_dtor(Point* pthis) { (void)pthis; }

Circle* Circle_new3(double x0, double y0, double r0)
{
  Circle* pthis = malloc( sizeof( Circle ) );
  pthis->point.x = x0;
  pthis->point.y = y0;
  pthis->r = r0;
  pthis->point.dtor  = Circle_dtor;
  pthis->point.print = Circle_print;
  return pthis;
}

Circle* Circle_new0() { return Circle_new3(0.0, 0.0, 1.0); }

void Circle_delete(Circle** pthis)
{
  if(pthis && *pthis)
  {
    (*pthis)->point.dtor(&(*pthis)->point);
    free(*pthis); *pthis = NULL;
  }
}

Circle* Circle_copy(Circle* c)
{
  Circle* pthis = malloc( sizeof( Circle ) );
  memcpy(pthis, c, sizeof( Circle ) );
  return pthis;
}

double Circle_getR(Circle* pthis) { return pthis->r; }
void Circle_setR(Circle* pthis, double r0) { pthis->r = r0; }
void Circle_print(Point* pthis)
{
  printf("<Circle x: %f y: %f radius: %f>\n", pthis->x, pthis->y, ((Circle*)pthis)->r);
}

static void show_point(double x, double y)
{
  Point* p = Point_new2(x, y);
  p->print(p);
  Point_delete(&p);
}

static void show_circle(double x, double y, double r)
{
  Circle* c = Circle_new3(x, y, r);
  c->point.print(&c->point);
  Circle_delete(&c);
}

int main()
{
  show_point(0.0, 0.0);
  show_point(3.0, 4.0);
  show_point(0.0, 4.0);
  show_point(3.0, 0.0);
  show_circle(0.0, 0.0, 1.0);
  show_circle(3.0, 4.0, 1.0);
  show_circle(3.0, 4.0, 7.0);
  show_circle(0.0, 0.0, 10.0);
  show_circle(127.0, 0.0, 1.0);

  Point* p = Point_new2(1.25, 3.87);
  p->print(p);
  Point_setX(p, 10.81);
  p->print(p);
  Circle* c = Circle_new3(Point_getX(p), Point_getY(p), 21.4);
  c->point.print(&c->point);
  c->point.x = 1.0;
  Circle* c2 = Circle_copy(c);   /* copy constructor */
  c2->point.print(&c2->point);
  Circle_delete(&c2);
  Circle_delete(&c);
  Point_delete(&p);
  return 0;
}
