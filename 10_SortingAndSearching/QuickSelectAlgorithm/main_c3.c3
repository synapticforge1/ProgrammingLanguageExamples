// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int qselect(int[] v, int k)
{
	int len = (int)v.len;
	int st = 0;
	for (int i = 0; i < len - 1; i++)
	{
		if (v[i] > v[len - 1]) continue;
		int tmp = v[i]; v[i] = v[st]; v[st] = tmp;
		st++;
	}
	int tmp = v[len - 1]; v[len - 1] = v[st]; v[st] = tmp;

	if (k == st) return v[st];
	if (st > k) return qselect(v[:st], k);
	return qselect(v[st..], k - st);
}

fn void main()
{
	int[10] x = { 9, 8, 7, 6, 5, 0, 1, 2, 3, 4 };
	int[10] y;

	io::print("[");
	for (int i = 0; i < 10; i++)
	{
		y = x; // qselect modifies the array
		if (i > 0) io::print(", ");
		io::print(qselect(&y, i));
	}
	io::printn("]");
}
