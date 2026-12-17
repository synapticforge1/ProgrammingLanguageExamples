// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its std::tuple and std::tie.
#include <iostream>
#include <tuple>

std::tuple<int, int> addsub(int x, int y) {
   return std::make_tuple(x + y, x - y);
}

int main( ) {
   int sum{};
   int difference{};
   std::tie(sum, difference) = addsub(33, 12);
   std::cout << "33 + 12 = " << sum << "\n";
   std::cout << "33 - 12 = " << difference << "\n";
}
