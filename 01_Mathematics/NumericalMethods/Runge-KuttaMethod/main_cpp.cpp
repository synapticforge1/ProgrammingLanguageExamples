// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
#include <cstdio>
#include <math.h>

auto rk4(double f(double, double))
{
  return [f](double t, double y, double dt) -> double {
    double dy1 { dt * f( t     , y       ) },
           dy2 { dt * f( t+dt/2, y+dy1/2 ) },
           dy3 { dt * f( t+dt/2, y+dy2/2 ) },
           dy4 { dt * f( t+dt  , y+dy3   ) };
    return ( dy1 + 2*dy2 + 2*dy3 + dy4 ) / 6;
  };
}

int main(void)
{
  constexpr
    double TIME_MAXIMUM    {  10.0 },
           T_START         {   0.0 },
           Y_START         {   1.0 },
           DT              {   0.1 },
           WHOLE_TOLERANCE { 1e-12 };

  auto dy = rk4( [](double t, double y) -> double { return t*sqrt(y); } ) ;

  for (
      auto y { Y_START }, t { T_START };
      t <= TIME_MAXIMUM;
      y += dy(t,y,DT), t += DT
      )
    // ceilf rounds t to float first, so a t just above a whole number still gives that number
    if (ceilf(t)-t < WHOLE_TOLERANCE)
      printf("y(%4.1f) =%10.5f (relative error:%+12.4e)\n", t, y, y - pow(t*t+4,2)/16);

  return 0;
}
