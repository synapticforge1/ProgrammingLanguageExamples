// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared variable list. See ATTRIBUTION.md.
// The RC range program is kept; boost::int_least32_t is std::int_least32_t (no Boost here).
// Note (Zig 0.17, macOS): FLT_MAX is missing there when <iostream> comes before <cfloat>, and the other order breaks <complex>,
// so numeric_limits gives the largest float and double.
#include <iostream>
#include <climits>
#include <limits>
#include <cstdint>
#include <complex>

std::int_least32_t foo;

int main() {
	std::cout << "The ranges of C++'s primitive data types are:" << std::endl << std::endl;

	std::cout << "a  char ranges from          : " << CHAR_MIN << " to " << CHAR_MAX << std::endl;
	std::cout << "a  short char ranges from    : " << SCHAR_MIN << " to " << SCHAR_MAX << std::endl;
	std::cout << "an unsigned char ranges from : " << 0 << " to " << UCHAR_MAX << std::endl << std::endl;

	std::cout << "a  short int ranges from          : " << SHRT_MIN << " to " << SHRT_MAX << std::endl;
	std::cout << "an unsigned short int ranges from : " << 0 << " to " << USHRT_MAX << std::endl << std::endl;

	std::cout << "an int ranges from          : " << INT_MIN << " to " << INT_MAX << std::endl;
	std::cout << "an unsigned int ranges from : " << 0 << " to " << UINT_MAX << std::endl << std::endl;

	std::cout << "a  long int ranges from               : " << LONG_MIN << " to " << LONG_MAX << std::endl;
	std::cout << "an unsigned long int ranges from      : " << 0 << " to " << ULONG_MAX << std::endl;
	std::cout << "a  long long int ranges from          : " << LLONG_MIN << " to " << LLONG_MAX << std::endl;
	std::cout << "an unsigned long long int ranges from : " << 0 << " to " << ULLONG_MAX <<std::endl << std::endl;

	std::cout << "a  float ranges from : " << -std::numeric_limits<float>::max() << " to " << +std::numeric_limits<float>::max() << std::endl << std::endl;

	std::cout << "a  double ranges from : " << -std::numeric_limits<double>::max() << " to " << +std::numeric_limits<double>::max() << std::endl << std::endl;

	int i = 5;
	char r = '5';
	double f = 5.;
	std::complex<double> c(0, 5);
	std::cout << "i: " << sizeof(i) << " bytes" << std::endl;
	std::cout << "r: " << sizeof(r) << " bytes" << std::endl;
	std::cout << "f: " << sizeof(f) << " bytes" << std::endl;
	std::cout << "c: " << sizeof(c) << " bytes" << std::endl;
	std::int_least8_t iMin = 5;
	unsigned char rMin = '5';
	float fMin = 5.f;
	std::complex<float> cMin(0, 5);
	std::cout << "iMin: " << sizeof(iMin) << " bytes" << std::endl;
	std::cout << "rMin: " << sizeof(rMin) << " bytes" << std::endl;
	std::cout << "fMin: " << sizeof(fMin) << " bytes" << std::endl;
	std::cout << "cMin: " << sizeof(cMin) << " bytes" << std::endl;
	std::cout << "foo (int_least32_t): " << sizeof(foo) << " bytes" << std::endl;
}
