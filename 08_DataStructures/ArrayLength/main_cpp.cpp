// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <array>
#include <iostream>
#include <string>

int main()
{
    std::array<std::string, 4> array { "foo", "bar", "baz", "biff" };
    std::cout << "the array has " << array.size() << " elements" << std::endl;
    return 0;
}
