// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>

// Park-Miller "minstd" generator, the same in every language: state starts at 1.
unsigned long long state = 1;

unsigned int randrange(unsigned int n) {
	state = state * 48271 % 2147483647;
	return (unsigned int)(state % n);
}

unsigned int one_of_n(unsigned int n) {
	unsigned int choice = 0;
	for(unsigned int i = 1; i < n; ++i) {
		if(!randrange(i + 1))
			choice = i;
	}
	return choice;
}

int main() {
	unsigned int results[10] = {0};
	for(unsigned int i = 0; i < 1000000; ++i)
		results[one_of_n(10)]++;
	std::cout << '[';
	for(int i = 0; i < 10; ++i)
		std::cout << results[i] << (i == 9 ? "]" : ", ");
	std::cout << '\n';
}
