// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
module exponentialsearch;

import std::io;
import std::math;

fn sz binary_search(long[] lys, long val)
{
	sz first = 0;
	sz last = lys.len - 1;
	sz index = -1;
	while (first <= last && index == -1)
	{
		sz mid = (first + last) / 2;
		if (lys[mid] == val)
		{
			index = mid;
		}
		else if (val < lys[mid])
		{
			last = mid - 1;
		}
		else
		{
			first = mid + 1;
		}
	}
	return index;
}

fn sz exponential_search(long[] lys, long val)
{
	if (lys[0] == val) return 0;
	sz index = 1;
	while (index < lys.len && lys[index] <= val) index *= 2;
	return binary_search(lys[:math::min(index, lys.len)], val);
}

fn void show(long[] lys, long val)
{
	sz index = exponential_search(lys, val);
	if (index >= 0)
	{
		io::printfn("%d: index %d", val, index);
	}
	else
	{
		io::printfn("%d: not in the list", val);
	}
}

fn int main(String[] args)
{
	long[] numbers = { 1, 2, 3, 4, 5, 6, 7, 8 };
	long[] number_vals = { 3, 1, 8, 0, 9 };
	io::printn(numbers);
	foreach (val : number_vals) show(numbers, val);

	long[] primes = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
	long[] prime_vals = { 2, 3, 13, 29, 31, 1, 12, 40 };
	io::printn(primes);
	foreach (val : prime_vals) show(primes, val);
	return 0;
}
