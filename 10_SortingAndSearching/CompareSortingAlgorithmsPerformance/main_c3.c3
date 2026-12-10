// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;
import std::time;

int fill_constant;

fn void fillwithconst(int[] v, int n)
{
	for (int i = 0; i < n; i++) v[i] = fill_constant;
}

fn void fillwithrange(int[] v, int n)
{
	for (int i = 0; i < n; i++) v[i] = i + 1;
}

// fixed-seed LCG instead of rand() so every language produces the same sequence
fn void shuffledrange(int[] v, int n)
{
	uint state = 12345;
	for (int i = 0; i < n; i++)
	{
		state = (state * 1103515245u + 12345u) & 0x7fffffffu;
		v[i] = 1 + (int)((state >> 8) % (uint)(10 * n));
	}
}

fn void bubble_sort(int[] a, int size)
{
	int n = size;
	while (n != 0)
	{
		int n2 = 0;
		for (int i = 1; i < n; i++)
		{
			if (a[i - 1] > a[i])
			{
				int t = a[i];
				a[i] = a[i - 1];
				a[i - 1] = t;
				n2 = i;
			}
		}
		n = n2;
	}
}

fn void insertion_sort(int[] a, int size)
{
	for (int index = 1; index < size; index++)
	{
		int value = a[index];
		int sub = index - 1;
		while (sub >= 0 && a[sub] > value)
		{
			a[sub + 1] = a[sub];
			sub--;
		}
		a[sub + 1] = value;
	}
}

fn void quick_rec(int[] a, int first, int last)
{
	if (last - first < 1) return;
	int pivot = a[first + (last - first) / 2];
	int left = first;
	int right = last;
	while (left <= right)
	{
		while (a[left] < pivot) left++;
		while (a[right] > pivot) right--;
		if (left <= right)
		{
			int t = a[left];
			a[left] = a[right];
			a[right] = t;
			left++;
			right--;
		}
	}
	if (first < right) quick_rec(a, first, right);
	if (left < last) quick_rec(a, left, last);
}

fn void quick_sort(int[] a, int size) => quick_rec(a, 0, size - 1);

fn void radix_sort(int[] a, int size)
{
	int[300] output;
	int max = a[0];
	for (int i = 1; i < size; i++) if (a[i] > max) max = a[i];
	for (int exponent = 1; max / exponent > 0; exponent *= 10)
	{
		int[10] count;
		for (int i = 0; i < size; i++) count[(a[i] / exponent) % 10]++;
		for (int i = 1; i <= 9; i++) count[i] += count[i - 1];
		for (int i = size - 1; i >= 0; i--)
		{
			int t = (a[i] / exponent) % 10;
			output[count[t] - 1] = a[i];
			count[t]--;
		}
		for (int i = 0; i < size; i++) a[i] = output[i];
	}
}

fn void shell_sort(int[] a, int size)
{
	int[8] gaps = { 701, 301, 132, 57, 23, 10, 4, 1 }; // Marcin Ciura's gap sequence
	foreach (gap : gaps)
	{
		for (int i = gap; i < size; i++)
		{
			int temp = a[i];
			int j = i;
			while (j >= gap && a[j - gap] > temp)
			{
				a[j] = a[j - gap];
				j -= gap;
			}
			a[j] = temp;
		}
	}
}

alias Action = fn void(int[], int);

fn void main()
{
	String[3] seqnames = { "All Ones", "Ascending", "Random" };
	Action[3] seqs = { &fillwithconst, &fillwithrange, &shuffledrange };
	String[5] sortnames = { "Bubble", "Insert", "Quick", "Radix", "Shell" };
	Action[5] sorts = { &bubble_sort, &insertion_sort, &quick_sort, &radix_sort, &shell_sort };
	int[4] datlengths = { 1, 10, 100, 300 };
	int[300] tobesorted;

	fill_constant = 1;

	foreach (n : datlengths)
	{
		for (int j = 0; j < 3; j++)
		{
			for (int i = 0; i < 5; i++)
			{
				bool ok = true;
				long sum = 0;
				seqs[j](&tobesorted, n);
				Clock t0 = clock::now();
				sorts[i](&tobesorted, n);
				NanoDuration d = t0.to_now();
				for (int z = 0; z < n; z++)
				{
					if (z > 0 && tobesorted[z - 1] > tobesorted[z]) ok = false;
					sum += tobesorted[z];
				}
				io::printfn("%s %s n=%d sorted=%s sum=%d", seqnames[j], sortnames[i], n, ok ? "true" : "false", sum);
				io::eprintfn("time %s %s n=%d: %d us", seqnames[j], sortnames[i], n, (long)d / 1000);
			}
		}
	}
}
