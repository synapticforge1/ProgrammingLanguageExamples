// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <vector>

// This is a template function that works for any array-like object
template <typename Array>
void demonstrate(Array& array)
{
  array.at(0) = 2;               // safe element access: throws if out of bounds
  std::cout << array[0] << '\n'; // retrieve an element
}

int main()
{
  // Dynamic array
  auto dynamic_array = std::vector<int>{ 1 };
  dynamic_array.push_back(3); // dynamically grows to accept new element

  demonstrate(dynamic_array);
}
