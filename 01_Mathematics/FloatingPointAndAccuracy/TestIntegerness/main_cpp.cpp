// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Reduced to double and std::complex<double>; the complex test also checks the real part (the RC one tested only the imaginary part).
#include <complex>
#include <cmath>
#include <cstdio>
#include <vector>

template<class Type>
struct Precision
{
public:
	static Type GetEps()
	{
		return eps;
	}

	static void SetEps(Type e)
	{
		eps = e;
	}

private:
	static Type eps;
};

template<class Type> Type Precision<Type>::eps = static_cast<Type>(1E-7);

template<class DigType>
bool IsDoubleEqual(DigType d1, DigType d2)
{
	return (fabs(d1 - d2) < Precision<DigType>::GetEps());
}

template<class DigType>
DigType IntegerPart(DigType value)
{
	return (value > 0) ? floor(value) : ceil(value);
}

template<class DigType>
DigType FractionPart(DigType value)
{
	return fabs(IntegerPart<DigType>(value) - value);
}

template<class Type>
bool IsInteger(const Type& value)
{
	return false;
}

template<>
bool IsInteger<double>(const double& value)
{
	double zero = double();
	return IsDoubleEqual<double>(FractionPart<double>(value), zero);
}

template<>
bool IsInteger<std::complex<double> >(const std::complex<double>& value)
{
	double zero = double();
	return IsInteger<double>(value.real()) && IsDoubleEqual<double>(value.imag(), zero);
}

static const char* py(bool b)
{
	return b ? "True" : "False";
}

int main()
{
	std::vector<std::complex<double> > list = {
		{1.0, 0}, {2, 0}, {3.0, 0.0}, {4.1, 0}, {3, 4}, {5.6, 0}
	};
	std::printf("[");
	for (size_t i = 0; i < list.size(); i++)
		std::printf("%s%s", i ? ", " : "", py(IsInteger(list[i])));
	std::printf("]\n");

	std::puts(py(IsInteger(25.000000)));
	std::puts(py(IsInteger(24.999999)));
	std::puts(py(IsInteger(25.000100)));
	std::puts(py(IsInteger(-2.1e120)));
	std::puts(py(IsInteger(-5e-2)));
	std::puts(py(IsInteger(std::nan(""))));
	std::puts(py(IsInteger(HUGE_VAL)));
	std::puts(py(IsInteger(std::complex<double>(5.0, 0.0))));
	std::puts(py(IsInteger(std::complex<double>(5, -5))));
	return 0;
}
