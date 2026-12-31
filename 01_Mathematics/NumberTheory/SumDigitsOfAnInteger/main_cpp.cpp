// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <cmath>
#include <cstdlib>
int SumDigits(const unsigned long long int digits, const int BASE = 10) {
    int sum = 0;
    unsigned long long int x = digits;
    for (int i = log(digits)/log(BASE); i>0; i--){
        const double z = std::pow(BASE,i);
	  const unsigned long long int t = x/z;
	  sum += t;
	  x -= t*z;
    }
    return x+sum;
}

int main() {
        // The sign is dropped first (std::llabs), as main_py.py does with abs().
        std::cout << SumDigits(1) << '\n'
                  << SumDigits(12345) << '\n'
                  << SumDigits(std::llabs(-123045)) << '\n'
                  << SumDigits(0xfe, 16) << '\n'
                  << SumDigits(0xf0e, 16) << '\n';
        return 0;
}
