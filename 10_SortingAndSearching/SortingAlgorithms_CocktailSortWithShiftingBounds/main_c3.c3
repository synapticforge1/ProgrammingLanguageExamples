// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module cocktail;

import std::io;

fn void sort_array(int[] a)
{
	int b = 0;
	int e = (int) a.len - 1;
	while (b <= e)
	{
		int nb = e;
		int ne = b;
		for (int i = b; i < e; i++)
		{
			if (a[i] > a[i + 1])
			{
				int t = a[i];
				a[i] = a[i + 1];
				a[i + 1] = t;
				ne = i;
			}
		}
		e = ne;
		for (int i = e - 1; i >= b; i--)
		{
			if (a[i] > a[i + 1])
			{
				int t = a[i];
				a[i] = a[i + 1];
				a[i + 1] = t;
				nb = i;
			}
		}
		b = nb + 1;
	}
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

fn int main(String[] args)
{
	int[10] a = { 7, 6, 5, 9, 8, 4, 3, 1, 2, 0 };
	show(&a);
	sort_array(&a);
	show(&a);
	return 0;
}
