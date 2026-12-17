// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>

int main(int argc, const char* argv[]) {
    for (int i = 1; i < argc; ++i)
        std::cout << "argument #" << i - 1 << " is " << argv[i] << '\n';
}
