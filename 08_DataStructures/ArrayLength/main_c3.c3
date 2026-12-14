// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	String[] arr = { "foo", "bar", "baz", "biff" };
	io::printfn("the array has %d elements", arr.len);
	return 0;
}
