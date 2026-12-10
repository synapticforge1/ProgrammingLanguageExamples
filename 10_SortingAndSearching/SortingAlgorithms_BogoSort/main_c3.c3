// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
module main;
import std::io;

uint state = 12345;

fn uint rnd()
{
	state = state * 1664525 + 1013904223;
	return state >> 16;
}

fn bool is_sorted(int[] a)
{
	for (usz i = 1; i < a.len; i++)
	{
		if (a[i] < a[i - 1]) return false;
	}
	return true;
}

fn void shuffle(int[] a)
{
	for (usz i = a.len - 1; i >= 1; i--)
	{
		usz j = rnd() % (i + 1);
		int t = a[i];
		a[i] = a[j];
		a[j] = t;
	}
}

fn void bogosort(int[] a)
{
	while (!is_sorted(a)) shuffle(a);
}

fn void show(int[] a)
{
	foreach (i, v : a)
	{
		if (i > 0) io::print(" ");
		io::printf("%d", v);
	}
	io::printn("");
}

fn void main()
{
	int[6] numbers = { 4, 2, 5, 1, 3, 2 };
	show(&numbers);
	bogosort(&numbers);
	show(&numbers);
}
