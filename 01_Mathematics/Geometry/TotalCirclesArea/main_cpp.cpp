// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code C++ solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are printed with snprintf %.14g (14 significant digits), plus ".0" on a whole number.
#include <algorithm>
#include <array>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

struct Circle { double x, y, r; };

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

// Van der Corput sequence, term n in the given base
double vdc(long n, int base)
{
  double v = 0.0, denom = 1.0;
  while (n > 0) {
    denom *= base;
    int rem = static_cast<int>(n % base);
    n /= base;
    v += rem / denom;
  }
  return v;
}

std::array<double, 4> bounding_box(const std::vector<Circle>& cs)
{
  double minx = 1e300, maxx = -1e300, miny = 1e300, maxy = -1e300;
  for (const Circle& c : cs) {
    minx = std::min(minx, c.x - c.r);
    maxx = std::max(maxx, c.x + c.r);
    miny = std::min(miny, c.y - c.r);
    maxy = std::max(maxy, c.y + c.r);
  }
  return {minx, maxx, miny, maxy};
}

bool circle_is_in_circle(const Circle& c1, const Circle& c2)
{
  double dx = c2.x - c1.x, dy = c2.y - c1.y;
  return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r);
}

void remove_covered_circles(std::vector<Circle>& cs)
{
  for (size_t i = 0; i < cs.size(); i++)
    for (size_t j = cs.size() - 1; j > i; j--)
      if (circle_is_in_circle(cs[i], cs[j]))
        cs.erase(cs.begin() + j);
}

int main()
{
  std::vector<Circle> circles = {
    { 1.6417233788, 1.6121789534, 0.0848270516 },
    { -1.4944608174, 1.2077959613, 1.1039549836 },
    { 0.6110294452, -0.6907087527, 0.9089162485 },
    { 0.3844862411, 0.2923344616, 0.2375743054 },
    { -0.2495892950, -0.3832854473, 1.0845181219 },
    { 1.7813504266, 1.6178237031, 0.8162655711 },
    { -0.1985249206, -0.8343333301, 0.0538864941 },
    { -1.7011985145, -0.1263820964, 0.4776976918 },
    { -0.4319462812, 1.4104420482, 0.7886291537 },
    { 0.2178372997, -0.9499557344, 0.0357871187 },
    { -0.6294854565, -1.3078893852, 0.7653357688 },
    { 1.7952608455, 0.6281269104, 0.2727652452 },
    { 1.4168575317, 1.0683357171, 1.1016025378 },
    { 1.4637371396, 0.9463877418, 1.1846214562 },
    { -0.5263668798, 1.7315156631, 1.4428514068 },
    { -1.2197352481, 0.9144146579, 1.0727263474 },
    { -0.1389358881, 0.1092805780, 0.7350208828 },
    { 1.5293954595, 0.0030278255, 1.2472867347 },
    { -0.5258728625, 1.3782633069, 1.3495508831 },
    { -0.1403562064, 0.2437382535, 1.3804956588 },
    { 0.8055826339, -0.0482092025, 0.3327165165 },
    { -0.6311979224, 0.7184578971, 0.2491045282 },
    { 1.4685857879, -0.8347049536, 1.3670667538 },
    { -0.6855727502, 1.6465021616, 1.0593087096 },
    { 0.0152957411, 0.0638919221, 0.9771215985 }
  };

  std::stable_sort(circles.begin(), circles.end(), [](const Circle& a, const Circle& b) { return a.r > b.r; });

  std::cout << "Originally " << circles.size() << " circles\n";
  auto bb = bounding_box(circles);
  std::cout << "Bounding box: (" << fmt(bb[0]) << ", " << fmt(bb[1]) << ", " << fmt(bb[2]) << ", " << fmt(bb[3]) << ")\n";
  remove_covered_circles(circles);
  std::cout << "  down to " << circles.size() << "  due to some being wholly covered by others\n";

  bb = bounding_box(circles);
  double minx = bb[0], maxx = bb[1], miny = bb[2], maxy = bb[3];
  std::vector<Circle> circles2;
  for (const Circle& c : circles) circles2.push_back({c.x - minx, c.y - miny, c.r * c.r});
  double scalex = maxx - minx, scaley = maxy - miny;
  long pcount = 0, inside = 0;
  std::string last;

  for (;;) {
    pcount++;
    double px = vdc(pcount - 1, 2) * scalex, py = vdc(pcount - 1, 3) * scaley;
    for (const Circle& c : circles2) {
      double dx = px - c.x, dy = py - c.y;
      if (dx * dx + dy * dy <= c.r) {
        inside++;
        break;
      }
    }
    if (pcount % 100000 == 0) {
      double area = (static_cast<double>(inside) / static_cast<double>(pcount)) * scalex * scaley;
      char line[96];
      std::snprintf(line, sizeof line, "Points: %8ld, Area estimate: ", pcount);
      std::cout << line << fmt(area) << "\n";
      char cur[32];
      std::snprintf(cur, sizeof cur, "%.4f", area);
      if (last == cur) break;
      last = cur;
    }
  }

  std::cout << "The value has settled to " << last << "\n";
}
