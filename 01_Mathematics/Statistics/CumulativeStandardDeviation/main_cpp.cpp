// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
// A stateful function object (a class with operator()) that takes one number at a time.
#include <cassert>
#include <cmath>
#include <cstdio>
#include <string>
#include <vector>
#include <iostream>

template<int N> struct MomentsAccumulator_
{
	std::vector<double> m_;
	MomentsAccumulator_() : m_(N + 1, 0.0) {}
	void operator()(double v)
	{
		double inc = 1.0;
		for (auto& mi : m_)
		{
			mi += inc;
			inc *= v;
		}
	}
};

double Stdev(const std::vector<double>& moments)
{
	assert(moments.size() > 2);
	assert(moments[0] > 0.0);
	const double mean = moments[1] / moments[0];
	const double meanSquare = moments[2] / moments[0];
	// Note (ARM, RISC-V): the C++ compiler fuses a - b * c into one rounding step there, but not on x64, so the last digits
	// differ (the third result is 0.94280904158206291 or 0.94280904158206258); the 14 printed digits do not.
	return sqrt(meanSquare - mean * mean);
}

// 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
std::string fmt(double x)
{
	char buf[64];
	std::snprintf(buf, sizeof buf, "%.14g", x);
	std::string s = buf;
	if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
		s += ".0";
	return s;
}

int main(void)
{
	std::vector<int> data({ 2, 4, 4, 4, 5, 5, 7, 9 });
	MomentsAccumulator_<2> accum;
	for (auto d : data)
	{
		accum(d);
		std::cout << d << ", " << fmt(Stdev(accum.m_)) << "\n";
	}
}
