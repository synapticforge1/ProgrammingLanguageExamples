// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void stoogeSort(int[] a, int i, int j)
{
	if (a[j] < a[i])
	{
		int t = a[i];
		a[i] = a[j];
		a[j] = t;
	}
	if (j - i > 1)
	{
		int t = (j - i + 1) / 3;
		stoogeSort(a, i, j - t);
		stoogeSort(a, i + t, j);
		stoogeSort(a, i, j - t);
	}
}

fn void show(int[] a)
{
	foreach (k, v : a)
	{
		io::printf("%d%s", v, k == a.len - 1 ? "\n" : " ");
	}
}

fn void main()
{
	int[10] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
	show(&a);
	stoogeSort(&a, 0, 9);
	show(&a);
}
