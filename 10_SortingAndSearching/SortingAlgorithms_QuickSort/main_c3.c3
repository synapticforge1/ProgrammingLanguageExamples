// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void quicksort(int[] a)
{
	int len = (int)a.len;
	if (len < 2) return;

	int pivot = a[len / 2];

	int i = 0;
	int j = len - 1;
	for (;; i++, j--)
	{
		while (a[i] < pivot) i++;
		while (a[j] > pivot) j--;

		if (i >= j) break;

		int temp = a[i];
		a[i] = a[j];
		a[j] = temp;
	}

	quicksort(a[:i]);
	quicksort(a[i..]);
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
	quicksort(&a);
	show(&a);
}
