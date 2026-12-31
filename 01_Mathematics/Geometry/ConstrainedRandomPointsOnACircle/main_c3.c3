// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import std::io;

fn void? write_ppm(int[] cells)
{
	File f = file::open("circle.ppm", "wb")!; // binary: keep LF line endings
	defer (void)f.close();
	io::fprint(&f, "P3\n31 31\n255\n")!;
	for (int r = 0; r < 31; r++)
	{
		for (int c = 0; c < 31; c++)
		{
			if (c > 0) io::fprint(&f, " ")!;
			io::fprint(&f, cells[r * 31 + c] == 1 ? "255 0 255" : "0 0 0")!;
		}
		io::fprint(&f, "\n")!;
	}
}

fn int main()
{
	int[404] px;
	int[404] py;
	int n = 0;
	for (int y = -15; y <= 15; y++)
	{
		for (int x = -15; x <= 15; x++)
		{
			int r2 = x * x + y * y;
			if (r2 >= 100 && r2 <= 225)
			{
				px[n] = x;
				py[n] = y;
				n++;
			}
		}
	}

	int[961] cells;
	ulong state = 1;
	for (int i = 0; i < 100; i++)
	{
		state = state * 48271 % 2147483647;
		int k = (int)(state % (ulong)n);
		cells[(py[k] + 15) * 31 + (px[k] + 15)] = 1;
	}
	int count = 0;
	foreach (v : cells) count += v;

	if (catch write_ppm(&cells)) return 1;
	io::printfn("Wrote circle.ppm with %d distinct points", count);
	return 0;
}
