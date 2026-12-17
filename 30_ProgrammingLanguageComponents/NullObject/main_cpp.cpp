// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <optional>

std::optional<int> maybeInt()
{
  return std::nullopt;
}

int main()
{
  std::optional<int> maybe = maybeInt();

  if(!maybe)
    std::cout << "x is None\n";
}
