// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// yes, bubble sort
fn void bubble_sort(int[] idx, int[] buf)
{
	for (int i = 0; i < idx.len; i++)
	{
		for (int j = i + 1; j < idx.len; j++)
		{
			if (idx[j] < idx[i]) { int t = idx[j]; idx[j] = idx[i]; idx[i] = t; }
		}
	}
	for (int i = 0; i < idx.len; i++)
	{
		for (int j = i + 1; j < idx.len; j++)
		{
			if (buf[idx[j]] < buf[idx[i]]) { int t = buf[idx[j]]; buf[idx[j]] = buf[idx[i]]; buf[idx[i]] = t; }
		}
	}
}

fn void main()
{
	int[8] values = { 7, 6, 5, 4, 3, 2, 1, 0 };
	int[3] idx = { 6, 1, 7 };

	bubble_sort(&idx, &values);

	io::printf("[");
	for (int i = 0; i < 8; i++)
	{
		if (i > 0) io::printf(", ");
		io::printf("%d", values[i]);
	}
	io::printn("]");
}
