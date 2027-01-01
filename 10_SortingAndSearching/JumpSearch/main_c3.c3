// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
module main;
import std::io;
import std::math;

fn long jump_search(long[] a, long val)
{
	long length = a.len;
	long jump = (long)math::sqrt((double)length);
	long left = 0;
	long right = 0;
	while (left < length && a[left] <= val)
	{
		right = min(length - 1, left + jump);
		if (a[left] <= val && a[right] >= val) break;
		left += jump;
	}
	if (left >= length || a[left] > val) return -1;
	right = min(length - 1, right);
	for (long i = left; i <= right && a[i] <= val; i++)
	{
		if (a[i] == val) return i;
	}
	return -1;
}

fn void show(long[] a, long val)
{
	long index = jump_search(a, val);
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
	long[] numbers = { 1, 2, 3, 4, 5, 6, 7, 8, 9 };
	io::printfn("%s", numbers);
	foreach (val : (long[]){ 5, 1, 9, 0, 10 }) show(numbers, val);

	long[] primes = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
	io::printfn("%s", primes);
	foreach (val : (long[]){ 2, 3, 13, 29, 31, 1, 12, 40 }) show(primes, val);
	return 0;
}
