// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <array>
#include <iostream>
#include <tuple>

template<typename T>
 void print(T const& t)
{
  std::cout << t << '\n';
}

template<typename First, typename ... Rest>
 void print(First const& first, Rest const& ... rest)
{
  std::cout << first << '\n';
  print(rest ...);
}

int main()
{
  print("Mary", "had", "a", "little", "lamb");
  std::array<const char*, 4> args = {"Rosetta", "Code", "Is", "Awesome!"};
  std::apply([](auto const&... a) { print(a...); }, args);
}
