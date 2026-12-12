// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module verhoeff;

import std::io;

const int[10][10] D = {
	{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}, {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
	{2, 3, 4, 0, 1, 7, 8, 9, 5, 6}, {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
	{4, 0, 1, 2, 3, 9, 5, 6, 7, 8}, {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
	{6, 5, 9, 8, 7, 1, 0, 4, 3, 2}, {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
	{8, 7, 6, 5, 9, 3, 2, 1, 0, 4}, {9, 8, 7, 6, 5, 4, 3, 2, 1, 0},
};

const int[10] INV = {0, 4, 3, 2, 1, 5, 6, 7, 8, 9};

const int[10][8] P = {
	{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}, {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
	{5, 8, 0, 3, 7, 9, 6, 1, 4, 2}, {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
	{9, 4, 5, 3, 1, 2, 6, 8, 7, 0}, {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
	{2, 7, 9, 3, 8, 0, 6, 4, 1, 5}, {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
};

fn int verhoeff(String s, bool validate, bool verbose)
{
	if (verbose)
	{
		String t = validate ? "Validation" : "Check digit";
		io::printfn("\n%s calculations for %s:\n", t, s);
		io::printn(" i  ni  p[i,ni]   c");
		io::printn("------------------");
	}
	int len = (int)s.len;
	if (validate) len--;
	int c = 0;
	for (int i = len; i >= 0; i--)
	{
		int ni = (i == len && !validate) ? 0 : (int)(s[i] - '0');
		assert(ni >= 0 && ni < 10);
		int pi = P[(len - i) % 8][ni];
		c = D[c][pi];
		if (verbose) io::printfn("%2d  %d      %d    %d", len - i, ni, pi, c);
	}
	if (verbose && !validate) io::printfn("\ninv(%d) = %d", c, INV[c]);
	return validate ? (int)(c == 0) : INV[c];
}

fn int main()
{
	String[3] ss = {"236", "12345", "123456789012"};
	for (int i = 0; i < 3; i++)
	{
		String s = ss[i];
		bool verbose = i < 2;
		int c = verhoeff(s, false, verbose);
		io::printfn("\nThe check digit for '%s' is %d.", s, c);
		for (int j = 0; j < 2; j++)
		{
			String sc = string::tformat("%s%c", s, j == 0 ? (char)(c + '0') : '9');
			int v = verhoeff(sc, true, verbose);
			io::printfn("\nThe validation for '%s' is %s.", sc, v != 0 ? "correct" : "incorrect");
		}
	}
	return 0;
}
