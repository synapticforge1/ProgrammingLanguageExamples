// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int circle_sort(int[] a, int lo_in, int hi_in, int swaps_in)
{
	int lo = lo_in;
	int hi = hi_in;
	int swaps = swaps_in;
	if (lo == hi) return swaps;
	int high = hi;
	int low = lo;
	int mid = (hi - lo) / 2;
	while (lo < hi)
	{
		if (a[lo] > a[hi])
		{
			int t = a[lo];
			a[lo] = a[hi];
			a[hi] = t;
			swaps++;
		}
		lo++;
		hi--;
	}
	if (lo == hi)
	{
		if (a[lo] > a[hi + 1])
		{
			int t = a[lo];
			a[lo] = a[hi + 1];
			a[hi + 1] = t;
			swaps++;
		}
	}
	swaps = circle_sort(a, low, low + mid, swaps);
	swaps = circle_sort(a, low + mid + 1, high, swaps);
	return swaps;
}

fn void sort_array(int[] a)
{
	while (circle_sort(a, 0, (int)a.len - 1, 0) != 0) {}
}

fn void show(int[] a)
{
	foreach (i, v : a)
	{
		if (i > 0) io::print(" ");
		io::print(v);
	}
	io::printn("");
}

fn void main()
{
	int[10] a = { 5, -1, 101, -4, 0, 1, 8, 6, 2, 3 };
	show(&a);
	sort_array(&a);
	show(&a);
}
