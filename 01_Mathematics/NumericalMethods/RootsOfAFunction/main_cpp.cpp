// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The exact hit is tested before the sign change, as in main_py.py, and x is printed with six decimals and an exponent.
#include <iostream>

double f(double x)
{
	return (x*x*x - 3*x*x + 2*x);
}

int main()
{
	double step = 0.001; // Smaller step values produce more accurate and precise results
	double start = -1;
	double stop = 3;
	double value = f(start);
	bool sign = (value > 0);

	std::cout << std::scientific;

	// Check for root at start
	if ( 0 == value )
		std::cout << "Root found at " << start << std::endl;

	for(	double x = start + step;
			x <= stop;
			x += step )
	{
		value = f(x);

		if ( 0 == value )
			// We hit a root
			std::cout << "Root found at " << x << std::endl;
		else if ( ( value > 0 ) != sign )
			// We passed a root
			std::cout << "Root found near " << x << std::endl;

		// Update our sign
		sign = ( value > 0 );
	}
}
