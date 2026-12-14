// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <iomanip>

template<typename Coordinate> struct Point
{
  Coordinate x, y;
};

int main()
{
  // a point with floating point coordinates
  Point<double> p = { 1.0, 2.5 };
  std::cout << std::fixed << std::setprecision(1)
            << "x=" << p.x << ", y=" << p.y << "\n";
  return 0;
}
