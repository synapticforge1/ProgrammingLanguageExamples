// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data (integer vectors, so the result prints as 3). See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	int[<3>] a = { 1, 3, -5 };
	int[<3>] b = { 4, -2, -1 };
	io::printn(a.dot(b));
	return 0;
}
