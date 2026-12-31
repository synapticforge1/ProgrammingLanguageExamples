// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (the table of divisors and partial sums). See ATTRIBUTION.md.
#include <cstdint>
#include <iostream>
#include <set>
#include <string>
#include <vector>

bool is_prime(const uint32_t& number) {
	if ( number % 2 == 0 ) {
		return number == 2;
	}

	uint32_t k = 3;
	while ( k * k <= number ) {
		if ( number % k == 0 ) {
			return false;
		}
		k += 2;
	}

	return true;
}

std::vector<uint32_t> proper_divisors(const uint32_t& number) {
	std::set<uint32_t> proper_divisors{};

	uint32_t divisor = 2;
	while ( divisor * divisor <= number ) {
		if ( number % divisor == 0 ) {
			proper_divisors.insert(divisor);
			proper_divisors.insert(number / divisor);
		}
		divisor += 1;
	}

	std::vector<uint32_t> result(proper_divisors.begin(), proper_divisors.end());
	return result;
}

// The partial sums when number is a Calmo number, otherwise an empty vector.
std::vector<uint32_t> calmo_partial_sums(const uint32_t& number, const std::vector<uint32_t>& prop_divisors) {
	std::vector<uint32_t> sums;
	if ( prop_divisors.empty() || prop_divisors.size() % 3 != 0 ) {
		return sums;
	}

	for ( uint32_t i = 0; i < prop_divisors.size(); i += 3 ) {
		uint32_t sum = prop_divisors[i] + prop_divisors[i + 1] + prop_divisors[i + 2];
		if ( ! is_prime(sum) ) {
			return std::vector<uint32_t>();
		}
		sums.push_back(sum);
	}
	return sums;
}

std::string join(const std::vector<uint32_t>& values) {
	std::string text;
	for ( size_t i = 0; i < values.size(); ++i ) {
		if ( i > 0 ) {
			text += ", ";
		}
		text += std::to_string(values[i]);
	}
	return text;
}

int main() {
	std::cout << "Calmo numbers under 1,000:" << "\n";
	std::cout << "Number  Eligible divisors           Partial sums" << "\n";
	std::cout << "------------------------------------------------" << "\n";
	for ( uint32_t n = 2; n < 1'000; ++n ) {
		std::vector<uint32_t> prop_divisors = proper_divisors(n);
		std::vector<uint32_t> sums = calmo_partial_sums(n, prop_divisors);
		if ( ! sums.empty() ) {
			std::string number = std::to_string(n);
			std::cout << std::string(3 - number.size(), ' ') << number << "     ["
				<< join(prop_divisors) << "]  \t[" << join(sums) << "]" << "\n";
		}
	}
}
