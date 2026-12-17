// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <cmath>
#include <print>
#include <cstdio>
#include <cstdlib>

auto compose(auto f, auto g) {
     return [=](auto x) { return f(g(x)); };
}

int main() {
  // the std functions are overloaded, so each is wrapped to a plain double function
  auto sin_ = [](double x) { return std::sin(x); };
  auto asin_ = [](double x) { return std::asin(x); };
  auto cos_ = [](double x) { return std::cos(x); };
  auto acos_ = [](double x) { return std::acos(x); };
  auto cube = [](double x) { return std::pow(x, 3.0); };
  auto cuberoot = [](double x) { return std::pow(x, 1.0 / 3.0); };

  // each value rounded to 14 significant digits (D74): snprintf "%.14g" rounds an exact tie to the even digit (std::format rounds it up), then strtod reads it back
  auto r14 = [](double x) { char b[64]; std::snprintf(b, sizeof b, "%.14g", x); return std::strtod(b, nullptr); };
  std::println("[{}, {}, {}]", r14(compose(sin_, asin_)(0.5)), r14(compose(cos_, acos_)(0.5)), r14(compose(cube, cuberoot)(0.5)));
}
