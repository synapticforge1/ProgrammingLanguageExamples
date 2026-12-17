// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to print the results. See ATTRIBUTION.md.
#include <climits>
#include <cstdlib>
#include <iostream>

int main() {
    std::size_t intsize = sizeof(int);
    std::cout << "sizeof(int) = " << intsize << " bytes\n";

    std::size_t intbits = CHAR_BIT * sizeof(int);
    std::cout << "an int has " << intbits << " bits\n";

    int a = 1;
    std::size_t a_size = sizeof a;
    std::cout << "sizeof a = " << a_size << " bytes\n";

    std::size_t size = sizeof(3 * 6 + 7.5);
    std::cout << "sizeof (3*6 + 7.5) = " << size << " bytes\n";

    std::cout << "sizeof(long) = " << sizeof(long) << " bytes\n";
    std::cout << "sizeof(void*) = " << sizeof(void *) << " bytes\n";
    return 0;
}
