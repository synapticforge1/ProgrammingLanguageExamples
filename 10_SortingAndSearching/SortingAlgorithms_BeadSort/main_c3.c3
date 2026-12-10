// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module bead_sort;

import std::io;

fn void bead_sort(int[] a)
{
	int len = (int)a.len;
	int max = a[0];
	for (int i = 1; i < len; i++)
	{
		if (a[i] > max) max = a[i];
	}

	char[] beads = mem::new_array(char, (usz)(max * len));
	defer free(beads);
	for (usz k = 0; k < beads.len; k++) beads[k] = 0;

	for (int i = 0; i < len; i++)
	{
		for (int j = 0; j < a[i]; j++) beads[i * max + j] = 1;
	}

	for (int j = 0; j < max; j++)
	{
		int sum = 0;
		for (int i = 0; i < len; i++)
		{
			sum += beads[i * max + j];
			beads[i * max + j] = 0;
		}
		for (int i = len - sum; i < len; i++) beads[i * max + j] = 1;
	}

	for (int i = 0; i < len; i++)
	{
		int j = 0;
		while (j < max && beads[i * max + j] != 0) j++;
		a[i] = j;
	}
}

fn void show(int[] a)
{
	foreach (i, v : a)
	{
		io::printf("%d%s", v, i == a.len - 1 ? "\n" : " ");
	}
}

fn void main()
{
	int[8] x = { 5, 3, 1, 7, 4, 1, 1, 20 };
	show(&x);
	bead_sort(&x);
	show(&x);
}
