// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Adapted from the Rosetta Code C3 solution (GFDL 1.3), updated for the shared test data and output. See ATTRIBUTION.md.
module rosettacode;

import std::io;

faultdef NOT_FOUND;

fn sz? bsearch(int[] arr, int x)
{
	sz i;
	sz j = arr.len - 1;
	while (i <= j)
	{
		sz k = i + ((j - i) / 2);
		switch
		{
			case arr[k] == x: return k;
			case arr[k] < x: i = k + 1;
			default: j = k - 1;
		}
	}
	return NOT_FOUND~;
}

fn sz? bsearch_r(int[] arr, int x, sz i, sz j)
{
	if (j < i) return NOT_FOUND~;

	sz k = i + ((j - i) / 2);

	switch
	{
		case arr[k] == x: return k;
		case arr[k] < x: return bsearch_r(arr, x, k + 1, j)!;
		default:
			if (k == 0) return NOT_FOUND~;
			return bsearch_r(arr, x, i, k - 1)!;
	}
}

fn void found(int x, sz i) => io::printfn("%d is at index %d.", x, i);
fn void missing(int x) => io::printfn("%d is not found.", x);

fn int main(String[] args)
{
	int[] arr = { -31, 0, 1, 2, 2, 4, 65, 83, 99, 782 };
	if (try i = bsearch(arr, 2)) { found(2, i); } else { missing(2); }
	if (try i = bsearch(arr, 782)) { found(782, i); } else { missing(782); }
	if (try i = bsearch_r(arr, 5, 0, arr.len - 1)) { found(5, i); } else { missing(5); }
	if (try i = bsearch_r(arr, -31, 0, arr.len - 1)) { found(-31, i); } else { missing(-31); }
	return 0;
}
