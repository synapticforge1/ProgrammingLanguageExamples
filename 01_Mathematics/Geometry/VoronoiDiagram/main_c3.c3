// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import std::io;

const int W = 60;
const int H = 60;
const int N = 12;

ulong state = 1;

fn int next_value(int limit)
{
	state = state * 48271 % 2147483647;
	return (int)(state % (ulong)limit);
}

fn void? write_ppm(int[N] nx, int[N] ny, int[N] nr, int[N] ng, int[N] nb)
{
	File f = file::open("voronoi.ppm", "wb")!; // binary: keep LF line endings
	defer (void)f.close();
	io::fprintf(&f, "P3\n%d %d\n255\n", W, H)!;
	for (int y = 0; y < H; y++)
	{
		for (int x = 0; x < W; x++)
		{
			int dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
			int j = 0;
			for (int i = 1; i < N; i++)
			{
				int d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
				if (d < dmin)
				{
					dmin = d;
					j = i;
				}
			}
			if (x > 0) io::fprint(&f, " ")!;
			io::fprintf(&f, "%d %d %d", nr[j], ng[j], nb[j])!;
		}
		io::fprint(&f, "\n")!;
	}
}

fn int main()
{
	int[N] nx;
	int[N] ny;
	int[N] nr;
	int[N] ng;
	int[N] nb;
	for (int i = 0; i < N; i++)
	{
		nx[i] = next_value(W);
		ny[i] = next_value(H);
		nr[i] = next_value(256);
		ng[i] = next_value(256);
		nb[i] = next_value(256);
	}
	if (catch write_ppm(nx, ny, nr, ng, nb)) return 1;
	io::printfn("Wrote voronoi.ppm with %d sites", N);
	return 0;
}
