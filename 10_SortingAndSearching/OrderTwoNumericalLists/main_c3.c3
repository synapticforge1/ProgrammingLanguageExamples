// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int list_cmp(int[] a, int[] b)
{
	usz l = a.len < b.len ? a.len : b.len;
	for (usz i = 0; i < l; i++)
	{
		if (a[i] == b[i]) continue;
		return a[i] > b[i] ? 1 : -1;
	}
	if (a.len == b.len) return 0;
	return a.len > b.len ? 1 : -1;
}

fn void show(int idx, int[] a)
{
	io::printf("list%d : [", idx);
	foreach (i, v : a)
	{
		if (i > 0) io::printf(", ");
		io::printf("%d", v);
	}
	io::printn("]");
}

fn void main()
{
	int[][] ls = {
		{1, 2, 3, 4, 5},
		{1, 2, 1, 5, 2, 2},
		{1, 2, 1, 5, 2},
		{1, 2, 1, 5, 2},
		{1, 2, 1, 3, 2},
		{1, 2, 0, 4, 4, 0, 0, 0},
		{1, 2, 0, 4, 4, 1, 0, 0},
	};
	foreach (i, l : ls) show((int)i + 1, l);
	io::printn();
	for (usz i = 0; i < ls.len - 1; i++)
	{
		io::printfn("list%d > list%d = %s", i + 1, i + 2, list_cmp(ls[i], ls[i + 1]) > 0 ? "True" : "False");
	}
}
