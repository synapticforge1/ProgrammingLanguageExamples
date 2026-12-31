// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (the Rosetta Code C++ solution keeps coordinates, not indexes, in its faces, so it cannot print the shared points and faces listing). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
#include <algorithm>
#include <array>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

using Point = std::array<double, 3>;
using Face = std::array<int, 4>;

struct Mesh {
  std::vector<Point> p;
  std::vector<Face> f;
};

// %.14g (14 significant digits, ties to even, D74), plus ".0" on a whole number (Python's repr); zero prints as 0.0
std::string fmt(double x)
{
  if (x == 0) return "0.0";
  char buf[64];
  std::snprintf(buf, sizeof buf, "%.14g", x);
  std::string s = buf;
  if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
    s += ".0";
  return s;
}

struct Edge {
  int lo, hi, f1, f2;
  Point center, point;
};

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
Mesh subdivide(const Mesh &m)
{
  int np = m.p.size(), nf = m.f.size();

  // face point: average of the face's points
  std::vector<Point> fp(nf);
  for (int f = 0; f < nf; f++)
    for (int j = 0; j < 3; j++) {
      double s = 0.0;
      for (int k = 0; k < 4; k++) s += m.p[m.f[f][k]][j];
      fp[f][j] = s / 4;
    }

  // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
  std::vector<int> keys;
  for (int f = 0; f < nf; f++)
    for (int k = 0; k < 4; k++) {
      int a = m.f[f][k], b = m.f[f][(k + 1) % 4];
      keys.push_back((std::min(a, b) * 1000 + std::max(a, b)) * 1000 + f);
    }
  std::sort(keys.begin(), keys.end());
  std::vector<Edge> edges;
  for (size_t i = 0; i < keys.size();) {
    Edge e{};
    e.lo = keys[i] / 1000000;
    e.hi = keys[i] / 1000 % 1000;
    e.f1 = keys[i] % 1000;
    if (i + 1 < keys.size() && keys[i + 1] / 1000 == keys[i] / 1000) {
      e.f2 = keys[i + 1] % 1000;
      i += 2;
    } else {
      e.f2 = -1;
      i += 1;
    }
    int f2 = e.f2 < 0 ? e.f1 : e.f2;
    for (int j = 0; j < 3; j++) {
      double s = m.p[e.lo][j] + m.p[e.hi][j];
      e.center[j] = s / 2;
      double t = fp[e.f1][j] + fp[f2][j];
      double cfp = t / 2;
      double u = e.center[j] + cfp;
      e.point[j] = u / 2;
    }
    edges.push_back(e);
  }
  int ne = edges.size();

  // sums of the face points and of the edge centers around each point
  std::vector<Point> tf(np, Point{0.0, 0.0, 0.0}), te(np, Point{0.0, 0.0, 0.0});
  std::vector<int> cf(np, 0), ce(np, 0);
  for (int f = 0; f < nf; f++)
    for (int k = 0; k < 4; k++) {
      int v = m.f[f][k];
      for (int j = 0; j < 3; j++) tf[v][j] = tf[v][j] + fp[f][j];
      cf[v]++;
    }
  for (const Edge &e : edges)
    for (int v : {e.lo, e.hi}) {
      for (int j = 0; j < 3; j++) te[v][j] = te[v][j] + e.center[j];
      ce[v]++;
    }

  // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
  Mesh o;
  o.p.resize(np + nf + ne);
  for (int v = 0; v < np; v++) {
    double n = cf[v];
    double m1 = (n - 3.0) / n, m2 = 1.0 / n, m3 = 2.0 / n;
    for (int j = 0; j < 3; j++) {
      double afp = tf[v][j] / cf[v];
      double ame = te[v][j] / ce[v];
      double p1 = m.p[v][j] * m1;
      double p2 = afp * m2;
      double p3 = ame * m3;
      double p4 = p1 + p2;
      o.p[v][j] = p4 + p3;
    }
  }
  for (int f = 0; f < nf; f++) o.p[np + f] = fp[f];
  for (int e = 0; e < ne; e++) o.p[np + nf + e] = edges[e].point;

  // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
  for (int f = 0; f < nf; f++) {
    int q[4], ed[4];
    for (int k = 0; k < 4; k++) {
      int a = m.f[f][k], b = m.f[f][(k + 1) % 4];
      int lo = std::min(a, b), hi = std::max(a, b);
      q[k] = a;
      ed[k] = -1;
      for (int e = 0; e < ne; e++)
        if (edges[e].lo == lo && edges[e].hi == hi) { ed[k] = np + nf + e; break; }
    }
    for (int k = 0; k < 4; k++)
      o.f.push_back(Face{q[k], ed[k], np + f, ed[(k + 3) % 4]});
  }
  return o;
}

int main()
{
  Mesh m;
  m.p = {
    {-1.0, 1.0, 1.0}, {-1.0, -1.0, 1.0}, {1.0, -1.0, 1.0}, {1.0, 1.0, 1.0},
    {1.0, -1.0, -1.0}, {1.0, 1.0, -1.0}, {-1.0, -1.0, -1.0}, {-1.0, 1.0, -1.0}
  };
  m.f = {
    {0, 1, 2, 3}, {3, 2, 4, 5}, {5, 4, 6, 7}, {7, 0, 3, 5}, {7, 6, 1, 0}, {6, 1, 2, 4}
  };

  std::cout << "Catmull-Clark subdivision of a cube, 2 iterations\n";
  for (int i = 0; i < 2; i++) {
    m = subdivide(m);
    std::cout << "iteration " << i + 1 << ": " << m.p.size() << " points, " << m.f.size() << " faces\n";
  }
  std::cout << "points\n";
  for (size_t i = 0; i < m.p.size(); i++)
    std::cout << i << " " << fmt(m.p[i][0]) << " " << fmt(m.p[i][1]) << " " << fmt(m.p[i][2]) << "\n";
  std::cout << "faces\n";
  for (size_t i = 0; i < m.f.size(); i++)
    std::cout << i << " " << m.f[i][0] << " " << m.f[i][1] << " " << m.f[i][2] << " " << m.f[i][3] << "\n";
  return 0;
}
