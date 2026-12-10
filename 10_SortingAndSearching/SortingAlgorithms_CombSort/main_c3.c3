// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void sort_array(int[] a)
{
	usz n = a.len;
	usz gap = n;
	bool swapped = true;
	while (gap > 1 || swapped)
	{
		gap = gap * 10 / 13;
		if (gap == 9 || gap == 10) gap = 11;
		if (gap < 1) gap = 1;
		swapped = false;
		for (usz i = 0; i + gap < n; i++)
		{
			usz j = i + gap;
			if (a[i] > a[j])
			{
				int temp = a[i];
				a[i] = a[j];
				a[j] = temp;
				swapped = true;
			}
		}
	}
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
	int[10] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
	show(&a);
	sort_array(&a);
	show(&a);
}
