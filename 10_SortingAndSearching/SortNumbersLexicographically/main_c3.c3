// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module lexsort;

import std::io;

fn int compare_strings(String a, String b)
{
	usz n = a.len < b.len ? a.len : b.len;
	for (usz i = 0; i < n; i++)
	{
		if (a[i] != b[i]) return (int)a[i] - (int)b[i];
	}
	return (int)a.len - (int)b.len;
}

fn void lex_order(int n)
{
	int first = 1;
	int last = n;
	if (n < 1)
	{
		first = n;
		last = 1;
	}
	usz k = (usz)(last - first + 1);
	String[] strs = mem::new_array(String, (sz)k);
	defer free(strs);
	for (int i = first; i <= last; i++)
	{
		strs[(usz)(i - first)] = string::format(mem, "%d", i);
	}
	// insertion sort by string comparison
	for (usz i = 1; i < k; i++)
	{
		String key = strs[i];
		usz j = i;
		while (j > 0 && compare_strings(strs[j - 1], key) > 0)
		{
			strs[j] = strs[j - 1];
			j--;
		}
		strs[j] = key;
	}
	io::printf("%3d: [", n);
	for (usz j = 0; j < k; j++)
	{
		io::printf("%s%s", j > 0 ? ", " : "", strs[j]);
		strs[j].free(mem);
	}
	io::printn("]");
}

fn void main()
{
	int[5] numbers = { 0, 5, 13, 21, -22 };
	io::printn("In lexicographical order:\n");
	foreach (n : numbers) lex_order(n);
}
