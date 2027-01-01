// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
module fibonaccisearch;

import std::io;
import std::math;

fn sz fibonacci_search(long[] lys, long val)
{
	sz fib_m_minus_2 = 0;
	sz fib_m_minus_1 = 1;
	sz fib_m = fib_m_minus_1 + fib_m_minus_2;
	while (fib_m < lys.len)
	{
		fib_m_minus_2 = fib_m_minus_1;
		fib_m_minus_1 = fib_m;
		fib_m = fib_m_minus_1 + fib_m_minus_2;
	}
	sz index = -1;
	while (fib_m > 1)
	{
		sz i = math::min(index + fib_m_minus_2, lys.len - 1);
		if (lys[i] < val)
		{
			fib_m = fib_m_minus_1;
			fib_m_minus_1 = fib_m_minus_2;
			fib_m_minus_2 = fib_m - fib_m_minus_1;
			index = i;
		}
		else if (lys[i] > val)
		{
			fib_m = fib_m_minus_2;
			fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2;
			fib_m_minus_2 = fib_m - fib_m_minus_1;
		}
		else
		{
			return i;
		}
	}
	if (fib_m_minus_1 != 0 && index < lys.len - 1 && lys[index + 1] == val) return index + 1;
	return -1;
}

fn void show(long[] lys, long val)
{
	sz index = fibonacci_search(lys, val);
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
	long[] numbers = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 };
	long[] number_vals = { 6, 1, 11, 0, 12 };
	io::printn(numbers);
	foreach (val : number_vals) show(numbers, val);

	long[] primes = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
	long[] prime_vals = { 2, 3, 13, 29, 31, 1, 12, 40 };
	io::printn(primes);
	foreach (val : prime_vals) show(primes, val);
	return 0;
}
