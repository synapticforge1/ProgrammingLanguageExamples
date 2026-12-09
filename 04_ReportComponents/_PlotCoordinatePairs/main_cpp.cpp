// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated to write an SVG file instead of drawing with Windows GDI (D16). See ATTRIBUTION.md.
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

const int x[] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
const int y10[] = {27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800};

void plot(const vector<int>& xs, const vector<int>& ys, const string& path)
{
    ofstream f(path, ios::binary); // binary: keep LF line endings
    f << "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n"
      << "<rect width=\"400\" height=\"300\" fill=\"white\"/>\n"
      << "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n"
      << "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n";
    for (int xv : xs)
        f << "<text x=\"" << 40 + 36 * xv << "\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">" << xv << "</text>\n";
    for (int v = 0; v <= 200; v += 50)
        f << "<text x=\"34\" y=\"" << 260 - v * 12 / 10 + 4 << "\" font-size=\"11\" text-anchor=\"end\">" << v << "</text>\n";
    f << "<polyline fill=\"none\" stroke=\"blue\" points=\"";
    for (size_t i = 0; i < xs.size(); i++)
        f << (i ? " " : "") << 40 + 36 * xs[i] << "," << 260 - (ys[i] * 12 + 50) / 100;
    f << "\"/>\n";
    for (size_t i = 0; i < xs.size(); i++)
        f << "<circle cx=\"" << 40 + 36 * xs[i] << "\" cy=\"" << 260 - (ys[i] * 12 + 50) / 100 << "\" r=\"3\" fill=\"red\"/>\n";
    f << "</svg>\n";
}

int main()
{
    vector<int> xs(begin(x), end(x)), ys(begin(y10), end(y10));
    plot(xs, ys, "plot.svg");
    cout << "Wrote plot.svg with " << xs.size() << " points" << endl;
    return 0;
}
