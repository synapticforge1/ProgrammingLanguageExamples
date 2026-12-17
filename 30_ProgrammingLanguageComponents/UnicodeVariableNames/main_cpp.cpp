// Rosetta Code: Unicode variable names - https://rosettacode.org/wiki/Unicode_variable_names
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
#include <cstdint>
#include <iostream>
#include <string>

int main() {
	uint32_t Δ = 1;
	double π = 3.14159;
	std::string 你好 = "Hello";
	Δ++;
	std::cout << Δ << std::endl;
	(void)π; (void)你好;
}
