// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn void show(int[] v)
{
	io::print("[");
	foreach (i, x : v)
	{
		if (i > 0) io::print(", ");
		io::printf("%d", x);
	}
	io::print("]");
}

fn int main(String[] args)
{
	// Run-time concatenation of arrays and slices can be done using
	// std::core::array::concat function as below:
	int[] a = { 1, 2, 3, 4, 5 };
	int[] b = { 6, 6, 6, 6, 6 };
	int[] c = array::concat(tmem, a, b);
	show(a);
	io::print(" ~ ");
	show(b);
	io::print(" => ");
	show(c);
	io::printn("");

	return 0;
}
