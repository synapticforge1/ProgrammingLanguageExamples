// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the result categories and the order of the checks follow main_py, the diameter case gives two equal circles; each value rounded to 14 significant digits with snprintf %.14g, D74). See ATTRIBUTION.md.
#include <iostream>
#include <cmath>
#include <cstdio>
#include <string>
#include <tuple>

struct point { double x, y; };

bool operator==(const point& lhs, const point& rhs)
{ return std::tie(lhs.x, lhs.y) == std::tie(rhs.x, rhs.y); }

enum result_category { ZERO_RADIUS, INFINITE, NONE, TWO };

using result_t = std::tuple<result_category, point, point>;

// %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr)
std::string fmt(double x)
{
  char buf[64];
  std::snprintf(buf, sizeof buf, "%.14g", x);
  std::string s = buf;
  if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
    s += ".0";
  return s;
}

double distance(point l, point r)
{ return std::hypot(l.x - r.x, l.y - r.y); }

result_t find_circles(point p1, point p2, double r)
{
    point ans1 { 1/0., 1/0.}, ans2 { 1/0., 1/0.};
    if (r == 0.) return std::make_tuple(ZERO_RADIUS, ans1, ans2);
    if (p1 == p2) return std::make_tuple(INFINITE, ans1, ans2);
    point center { p1.x/2 + p2.x/2, p1.y/2 + p2.y/2};
    double half_distance = distance(center, p1);
    if(half_distance > r)      return std::make_tuple(NONE,         ans1,   ans2);
    double root = sqrt(pow(r, 2.l) - pow(half_distance, 2.l)) / distance(p1, p2);
    ans1.x = center.x + root * (p1.y - p2.y);
    ans1.y = center.y + root * (p2.x - p1.x);
    ans2.x = center.x - root * (p1.y - p2.y);
    ans2.y = center.y - root * (p2.x - p1.x);
    return std::make_tuple(TWO, ans1, ans2);
}

void print(point p1, point p2, double r, result_t result, std::ostream& out = std::cout)
{
    point r1, r2; result_category res;
    std::tie(res, r1, r2) = result;
    char rad[64];
    std::snprintf(rad, sizeof rad, "%f", r);
    out << "Through points:\n  Pt(x=" << fmt(p1.x) << ", y=" << fmt(p1.y) << "),\n  Pt(x=" << fmt(p2.x) << ", y=" << fmt(p2.y)
        << ")\n  and radius " << rad << "\nYou can construct the following circles:\n";
    switch(res) {
      case ZERO_RADIUS:
        out << "  ERROR: radius of zero\n\n"; break;
      case NONE:
        out << "  ERROR: separation of points > diameter\n\n"; break;
      case INFINITE:
        out << "  ERROR: coincident points gives infinite number of Circles\n\n"; break;
      case TWO:
        out << "  Circle(x=" << fmt(r1.x) << ", y=" << fmt(r1.y) << ", r=" << fmt(std::fabs(r)) << ")\n"
            << "  Circle(x=" << fmt(r2.x) << ", y=" << fmt(r2.y) << ", r=" << fmt(std::fabs(r)) << ")\n\n"; break;
    }
}

int main()
{
    constexpr int size = 5;
    const point points[size*2] = {
        {0.1234, 0.9876}, {0.8765, 0.2345}, {0.0000, 2.0000}, {0.0000, 0.0000},
        {0.1234, 0.9876}, {0.1234, 0.9876}, {0.1234, 0.9876}, {0.8765, 0.2345},
        {0.1234, 0.9876}, {0.1234, 0.9876}
    };
    const double radius[size] = {2., 1., 2., .5, 0.};

    for(int i = 0; i < size; ++i)
        print(points[i*2], points[i*2 + 1], radius[i], find_circles(points[i*2], points[i*2 + 1], radius[i]));
}
