// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	int a = 42;
	assert(a == 42, "Error message");
	io::printn("Assertion passed: the value is 42");
	return 0;
}
