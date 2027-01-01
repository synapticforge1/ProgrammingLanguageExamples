// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
module main;
import std::io;

fn long interpolation_search(long[] a, long val)
{
	long low = 0;
	long high = (long)a.len - 1;
	while (low <= high && val >= a[low] && val <= a[high])
	{
		if (a[low] == a[high]) return low; // val lies between two equal numbers, so it is that number
		long index = low + (long)((double)(high - low) / (double)(a[high] - a[low]) * (double)(val - a[low]));
		if (a[index] == val) return index;
		if (a[index] < val)
		{
			low = index + 1;
		}
		else
		{
			high = index - 1;
		}
	}
	return -1;
}

fn void show(long[] a, long val)
{
	long index = interpolation_search(a, val);
	if (index >= 0)
	{
		io::printfn("%d: index %d", val, index);
	}
	else
	{
		io::printfn("%d: not in the list", val);
	}
}

fn int main()
{
	long[] numbers = { 1, 2, 3, 4, 5, 6, 7, 8 };
	io::printfn("%s", numbers);
	foreach (val : (long[]){ 6, 1, 8, 0, 9 }) show(numbers, val);

	long[] primes = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
	io::printfn("%s", primes);
	foreach (val : (long[]){ 2, 3, 13, 29, 31, 1, 12, 40 }) show(primes, val);

	long[] single = { 4 };
	io::printfn("%s", single);
	show(single, 4);
	return 0;
}
