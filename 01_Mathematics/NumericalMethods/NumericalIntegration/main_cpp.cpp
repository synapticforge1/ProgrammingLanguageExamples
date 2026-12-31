// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
#include <print>

// the integration routine
template<typename Method, typename F, typename Float>
 double integrate(F f, Float a, Float b, int steps, Method m)
{
  double s = 0;
  double h = (b-a)/steps;
  for (int i = 0; i < steps; ++i)
    s += m(f, a + h*i, h);
  return h*s;
}

// methods
class rectangular
{
public:
  enum position_type { left, middle, right };
  rectangular(position_type pos): position(pos) {}
  template<typename F, typename Float>
   double operator()(F f, Float x, Float h) const
  {
    switch(position)
    {
    case left:
      return f(x);
    case middle:
      return f(x+h/2);
    case right:
      break;
    }
    return f(x+h);
  }
private:
  const position_type position;
};

class trapezium
{
public:
  template<typename F, typename Float>
   double operator()(F f, Float x, Float h) const
  {
    return (f(x) + f(x+h))/2;
  }
};

class simpson
{
public:
  template<typename F, typename Float>
   double operator()(F f, Float x, Float h) const
  {
    return (f(x) + 4*f(x+h/2) + f(x+h))/6;
  }
};

double cube(double x) { return x*x*x; }
double reciprocal(double x) { return 1/x; }
double identity(double x) { return x; }

template<typename F>
 void test(const char* name, F f, double a, double b, int steps)
{
  for (const char* note : {"steps", "steps and fractions"})
  {
    auto show = [&](const char* rule, double result)
    {
      std::println("{} integrated using {}", name, rule);
      std::println("  from {:.1f} to {:.1f} ({} {}) = {:.7f}", a, b, steps, note, result);
    };
    show("leftRect", integrate(f, a, b, steps, rectangular(rectangular::left)));
    show("midRect", integrate(f, a, b, steps, rectangular(rectangular::middle)));
    show("rightRect", integrate(f, a, b, steps, rectangular(rectangular::right)));
    show("trapezium", integrate(f, a, b, steps, trapezium()));
    show("simpson", integrate(f, a, b, steps, simpson()));
  }
}

int main()
{
  test("cube", cube, 0.0, 1.0, 100);
  test("reciprocal", reciprocal, 1.0, 100.0, 1000);
  test("identity", identity, 0.0, 5000.0, 5000000);
  test("identity", identity, 0.0, 6000.0, 6000000);
}
