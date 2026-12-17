// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

String[8] bars = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" };

fn void sparkline(String line)
{
	double[64] nums;
	usz n = 0;
	usz start = 0;
	bool in_tok = false;
	for (usz i = 0; i <= line.len; i++)
	{
		bool sep = i == line.len || line[i] == ' ' || line[i] == ',';
		if (sep)
		{
			if (in_tok)
			{
				nums[n] = line[start:i - start].to_double()!!;
				n++;
				in_tok = false;
			}
		}
		else if (!in_tok)
		{
			in_tok = true;
			start = i;
		}
	}
	double mn = nums[0];
	double mx = nums[0];
	for (usz i = 0; i < n; i++)
	{
		if (nums[i] < mn) mn = nums[i];
		if (nums[i] > mx) mx = nums[i];
	}
	io::printf("\nNumbers: %s\n", line);
	io::printfn("  min: %f; max: %f", mn, mx);
	io::print("  ");
	for (usz i = 0; i < n; i++)
	{
		int k = (int)((nums[i] - mn) / (mx - mn) * 8);
		if (k > 7) k = 7;
		io::print(bars[k]);
	}
	io::printn("");
}

fn void main()
{
	sparkline("0 0 1 1");
	sparkline(" 0 1 19 20");
	sparkline(" 0 999 4000 4999 7000 7999");
	sparkline("1 2 3 4 5 6 7 8 7 6 5 4 3 2 1");
	sparkline("1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ");
}
