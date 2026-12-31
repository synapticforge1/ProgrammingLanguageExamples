// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
#include <cmath>
#include <print>
#include <utility>
using namespace std;

double getDifference(double b1, double b2)
{
  double r = fmod(b2 - b1, 360.0);
  if (r < -180.0)
    r += 360.0;
  if (r >= 180.0)
    r -= 360.0;
  return r;
}

int main()
{
  const pair<double, double> data[] = {
    {20, 45}, {-45, 45}, {-85, 90}, {-95, 90}, {-45, 125}, {-45, 145},
    {29.4803, -88.6381}, {-78.3251, -159.036},
    {-70099.74233810938, 29840.67437876723},
    {-165313.6666297357, 33693.9894517456},
    {1174.8380510598456, -154146.66490124757},
    {60175.77306795546, 42213.07192354373}};
  println(".-------- b1 --------.-------- b2 --------.-------- db --------.");
  for (const auto& d : data)
    println("| {:19.11f}| {:19.11f}| {:19.11f}|", d.first, d.second, getDifference(d.first, d.second));
  return 0;
}
